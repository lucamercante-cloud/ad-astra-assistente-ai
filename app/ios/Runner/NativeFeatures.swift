import AVFoundation
import Flutter
import UIKit
import Vision

/// Funzioni di iOS usate dall'app: testo dalle foto e lettura ad alta voce.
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
    case "speak":
      speak(
        texts: arguments["texts"] as? [String] ?? [],
        language: arguments["language"] as? String ?? "it-IT",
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
    default:
      result(FlutterMethodNotImplemented)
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
    texts: [String], language: String, rate: Double, result: @escaping FlutterResult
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

    let voice = bestVoice(for: language)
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
    let prefix = String(language.prefix(2))
    let best = AVSpeechSynthesisVoice.speechVoices()
      .filter { $0.language.hasPrefix(prefix) }
      .max { $0.quality.rawValue < $1.quality.rawValue }
    if let best = best, best.quality != .default {
      return best
    }
    return AVSpeechSynthesisVoice(language: language) ?? best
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
