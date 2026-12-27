import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/native_channel.dart';
import '../domain/text_line.dart';

final photoServiceProvider = Provider((ref) => PhotoService());

class PhotoService {
  final _picker = ImagePicker();

  /// JPEG più piccolo e senza dati nascosti, come il luogo dello scatto.
  Future<Uint8List> prepare(String path) => _thenDelete(
    path,
    () async => (await nativeChannel.invokeMethod<Uint8List>('preparePhoto', {
      'path': path,
      'maxSize': 1600,
    }))!,
  );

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

  /// Il riconoscimento avviene sul telefono.
  Future<String> readText(String path) => _thenDelete(path, () async {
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
  });

  Future<T> _thenDelete<T>(String path, Future<T> Function() action) async {
    try {
      return await action();
    } finally {
      try {
        await File(path).delete();
      } catch (_) {
        // iOS svuota comunque la cartella temporanea
      }
    }
  }
}
