import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/native_channel.dart';
import '../domain/text_line.dart';

final photoServiceProvider = Provider((ref) => PhotoService());

class PhotoService {
  final _picker = ImagePicker();

  /// Percorso di una copia temporanea, null se l'utente annulla.
  Future<String?> pick({required bool fromCamera}) async {
    final photo = await _picker.pickImage(
      source: fromCamera ? ImageSource.camera : ImageSource.gallery,
      // Senza i dati della foto (come il luogo) iOS non chiede il permesso
      // per tutta la libreria.
      requestFullMetadata: false,
      maxWidth: 4000,
      maxHeight: 4000,
      imageQuality: 95,
    );
    return photo?.path;
  }

  /// Il riconoscimento avviene sul telefono; la copia viene poi eliminata.
  Future<String> readText(String path) async {
    try {
      final lines = await nativeChannel.invokeListMethod<Map<Object?, Object?>>(
        'recognizeText',
        {'path': path},
      );
      return joinLines([
        for (final line in lines ?? const <Map<Object?, Object?>>[])
          TextLine(
            text: line['text']! as String,
            left: line['left']! as double,
            right: line['right']! as double,
            top: line['top']! as double,
            bottom: line['bottom']! as double,
          ),
      ]);
    } finally {
      try {
        await File(path).delete();
      } catch (_) {
        // iOS svuota comunque la cartella temporanea
      }
    }
  }
}
