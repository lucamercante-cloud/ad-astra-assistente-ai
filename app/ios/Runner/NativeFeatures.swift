import AVFoundation
import Flutter
import ImageIO
import NaturalLanguage
import Translation
import UIKit
import Vision

/// Funzioni di iOS usate dall'app: testo dalle foto, lettura ad alta voce e
/// traduzione.
/// Dart le chiama per nome attraverso il canale "ad_astra/native".
final class NativeFeatures: NSObject, AVSpeechSynthesizerDelegate {
  private static var shared: NativeFeatures?

  private let channel: FlutterMethodChannel
  private let synthesizer = AVSpeechSynthesizer()
  private var utterances: [AVSpeechUtterance] = []

  static func register(with registrar: FlutterPluginRegistrar) {
    shared = NativeFeatures(messenger: registrar.messenger())
  }

  private init(messenger: FlutterBinaryMessenger) {
    channel = FlutterMethodChannel(name: "ad_astra/native", binaryMessenger: messenger)
    super.init()
    synthesizer.delegate = self
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result: result)
    }
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "recognizeText":
      recognizeText(path: arguments["path"] as? String ?? "", result: result)
    case "preparePhoto":
      preparePhoto(
        path: arguments["path"] as? String ?? "",
        maxSize: arguments["maxSize"] as? Int ?? 1600,
        result: result)
    case "speak":
      speak(
        texts: arguments["texts"] as? [String] ?? [],
        language: arguments["language"] as? String,
        rate: arguments["rate"] as? Double ?? 0.5,
        result: result)
    case "pauseSpeech":
      result(synthesizer.pauseSpeaking(at: .word))
    case "resumeSpeech":
      result(synthesizer.continueSpeaking())
    case "stopSpeech":
      utterances = []
      synthesizer.stopSpeaking(at: .immediate)
      releaseAudio()
      result(nil)
    case "translationOptions", "translate":
      guard #available(iOS 26.0, *) else {
        result(FlutterError(code: "unsupported", message: nil, details: nil))
        return
      }
      runTranslation(call.method, arguments, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Foto da inviare

  /// Rimpicciolisce, raddrizza e ricrea la foto: il nuovo JPEG non contiene i
  /// dati dell'originale, come il luogo e il modello del telefono.
  private func preparePhoto(path: String, maxSize: Int, result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let options: [CFString: Any] = [
        kCGImageSourceCreateThumbnailFromImageAlways: true,
        kCGImageSourceCreateThumbnailWithTransform: true,
        kCGImageSourceThumbnailMaxPixelSize: maxSize,
      ]
      let url = URL(fileURLWithPath: path) as CFURL
      let data = CGImageSourceCreateWithURL(url, nil)
        .flatMap { CGImageSourceCreateThumbnailAtIndex($0, 0, options as CFDictionary) }
        .flatMap { UIImage(cgImage: $0).jpegData(compressionQuality: 0.85) }
      DispatchQueue.main.async {
        if let data = data {
          result(FlutterStandardTypedData(bytes: data))
        } else {
          result(FlutterError(code: "photo", message: nil, details: nil))
        }
      }
    }
  }

  // MARK: - Testo dalle foto

  /// Restituisce le righe con la posizione: da 0 a 1, partendo dall'alto.
  private func recognizeText(path: String, result: @escaping FlutterResult) {
    DispatchQueue.global(qos: .userInitiated).async {
      let request = VNRecognizeTextRequest()
      request.recognitionLevel = .accurate
      request.usesLanguageCorrection = true
      request.recognitionLanguages = ["it-IT", "en-US", "fr-FR", "de-DE", "es-ES"]
      if #available(iOS 16.0, *) {
        request.automaticallyDetectsLanguage = true
      }

      do {
        let url = URL(fileURLWithPath: path)
        try VNImageRequestHandler(url: url, options: [:]).perform([request])
        let lines: [[String: Any]] = (request.results ?? []).compactMap { observation in
          guard let text = observation.topCandidates(1).first?.string else { return nil }
          let box = observation.boundingBox
          return [
            "text": text,
            "left": Double(box.minX),
            "right": Double(box.maxX),
            "top": Double(1 - box.maxY),
            "bottom": Double(1 - box.minY),
          ]
        }
        DispatchQueue.main.async { result(lines) }
      } catch {
        DispatchQueue.main.async {
          result(FlutterError(code: "ocr", message: error.localizedDescription, details: nil))
        }
      }
    }
  }

  // MARK: - Lettura ad alta voce

  private func speak(
    texts: [String], language: String?, rate: Double, result: @escaping FlutterResult
  ) {
    utterances = []
    synthesizer.stopSpeaking(at: .immediate)
    do {
      // "playback" continua anche con lo schermo bloccato
      let session = AVAudioSession.sharedInstance()
      try session.setCategory(.playback, mode: .spokenAudio)
      try session.setActive(true)
    } catch {
      result(FlutterError(code: "speech", message: error.localizedDescription, details: nil))
      return
    }

    // Senza lingua si riconosce dal testo: una foto può essere in inglese.
    let voice = bestVoice(
      for: language ?? Self.detectLanguage(texts.joined(separator: " ")) ?? "it")
    utterances = texts.map { text in
      let utterance = AVSpeechUtterance(string: text)
      utterance.voice = voice
      utterance.rate = Float(rate)
      return utterance
    }
    utterances.forEach { synthesizer.speak($0) }
    result(nil)
  }

  /// La voce migliore tra quelle scaricate, altrimenti quella di iOS.
  private func bestVoice(for language: String) -> AVSpeechSynthesisVoice? {
    let locale = Self.speechLocale(language)
    let prefix = String(locale.prefix(while: { $0 != "-" })) + "-"
    // A parità di qualità vince l'accento giusto, per esempio en-US.
    func score(_ voice: AVSpeechSynthesisVoice) -> Int {
      voice.quality.rawValue * 2 + (voice.language == locale ? 1 : 0)
    }
    let best = AVSpeechSynthesisVoice.speechVoices()
      .filter { $0.language.hasPrefix(prefix) }
      .max { score($0) < score($1) }
    if let best = best, best.quality != .default {
      return best
    }
    return AVSpeechSynthesisVoice(language: locale) ?? best
  }

  /// Le voci vogliono anche il paese: "en" diventa "en-US".
  private static func speechLocale(_ language: String) -> String {
    guard #available(iOS 16.0, *) else { return language }
    let short = Locale.Language(identifier: language)
    let full = Locale.Language(identifier: short.maximalIdentifier)
    guard let code = full.languageCode?.identifier,
      let region = (short.region ?? full.region)?.identifier
    else { return language }
    return "\(code)-\(region)"
  }

  /// Lingua del testo, nil se non è abbastanza chiara.
  private static func detectLanguage(_ text: String) -> String? {
    let recognizer = NLLanguageRecognizer()
    recognizer.processString(String(text.prefix(2000)))
    guard
      let (language, confidence) = recognizer.languageHypotheses(withMaximum: 1).first,
      confidence > 0.6
    else { return nil }
    return language.rawValue
  }

  private func releaseAudio() {
    // Restituisce l'audio alle altre app, per esempio alla musica in pausa.
    try? AVAudioSession.sharedInstance().setActive(
      false, options: .notifyOthersOnDeactivation)
  }

  /// Ignora gli avvisi dei testi già sostituiti o fermati.
  private func notify(_ state: String, _ utterance: AVSpeechUtterance) {
    DispatchQueue.main.async {
      guard let index = self.utterances.firstIndex(where: { $0 === utterance }) else { return }
      if state == "finished" {
        guard index == self.utterances.count - 1 else { return }
        self.utterances = []
        self.releaseAudio()
      }
      self.channel.invokeMethod("speech", arguments: ["state": state, "index": index])
    }
  }

  func speechSynthesizer(
    _ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance
  ) {
    notify("playing", utterance)
  }

  func speechSynthesizer(
    _ synthesizer: AVSpeechSynthesizer, didPause utterance: AVSpeechUtterance
  ) {
    notify("paused", utterance)
  }

  func speechSynthesizer(
    _ synthesizer: AVSpeechSynthesizer, didContinue utterance: AVSpeechUtterance
  ) {
    notify("playing", utterance)
  }

  func speechSynthesizer(
    _ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance
  ) {
    notify("finished", utterance)
  }
}

// MARK: - Traduzione

@available(iOS 26.0, *)
extension NativeFeatures {
  private func runTranslation(
    _ method: String, _ arguments: [String: Any], result: @escaping FlutterResult
  ) {
    let source = arguments["source"] as? String
    let text = arguments["text"] as? String ?? ""
    let texts = arguments["texts"] as? [String] ?? []
    let target = arguments["target"] as? String ?? "it"

    Task { @MainActor in
      do {
        if method == "translate" {
          result(try await Self.translate(texts, from: source ?? "it", to: target))
        } else {
          result(await Self.translationOptions(for: text, source: source))
        }
      } catch TranslationError.notInstalled {
        result(FlutterError(code: "notInstalled", message: nil, details: nil))
      } catch {
        result(
          FlutterError(code: "translation", message: error.localizedDescription, details: nil))
      }
    }
  }

  /// Lingua di partenza e, per ogni altra, se è traducibile e già scaricata.
  private static func translationOptions(
    for text: String, source: String?
  ) async -> [String: Any] {
    let availability = LanguageAvailability()
    let supported = await availability.supportedLanguages
    let wanted = Locale.Language(identifier: source ?? detectLanguage(text) ?? "it")
    let from =
      supported.first { $0.minimalIdentifier == wanted.minimalIdentifier }
      ?? supported.first { $0.languageCode == wanted.languageCode }
      ?? wanted

    let italian = Locale(identifier: "it")
    var languages: [[String: Any]] = []
    for language in supported {
      let status = await availability.status(from: from, to: language)
      let code = language.minimalIdentifier
      languages.append([
        "code": code,
        "name": italian.localizedString(forIdentifier: code) ?? code,
        "supported": status != .unsupported,
        "installed": status == .installed,
      ])
    }
    languages.sort { ($0["name"] as? String ?? "") < ($1["name"] as? String ?? "") }
    return ["source": from.minimalIdentifier, "languages": languages]
  }

  private static func translate(
    _ texts: [String], from source: String, to target: String
  ) async throws -> [String] {
    let from = Locale.Language(identifier: source)
    let to = Locale.Language(identifier: target)
    guard await LanguageAvailability().status(from: from, to: to) == .installed else {
      throw TranslationError.notInstalled
    }
    let session = TranslationSession(installedSource: from, target: to)
    let requests = texts.map {
      TranslationSession.Request(sourceText: $0, clientIdentifier: nil)
    }
    // le risposte arrivano nello stesso ordine
    return try await session.translations(from: requests).map { $0.targetText }
  }
}
