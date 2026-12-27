import 'package:flutter/services.dart';

/// Collegamento con ios/Runner/NativeFeatures.swift: Dart chiama un metodo per
/// nome e aspetta la risposta. Fuori dall'iPhone lancia un errore.
const nativeChannel = MethodChannel('ad_astra/native');
