import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

/// Captures a high-resolution PNG from a [RepaintBoundary] and exports it via
/// `share_plus` (injectable for deterministic testing).
abstract class ShareCardExporter {
  Future<Uint8List> capturePng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  });

  Future<void> sharePng({
    required Uint8List pngBytes,
    required String fileName,
    required String text,
  });

  Future<void> shareTextFile({
    required String content,
    required String fileName,
    required String mimeType,
    required String subject,
  });
}

class DefaultShareCardExporter implements ShareCardExporter {
  const DefaultShareCardExporter();

  @override
  Future<Uint8List> capturePng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    final boundary =
        boundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('RepaintBoundary not ready for PNG capture.');
    }

    final image = await boundary.toImage(pixelRatio: pixelRatio);
    try {
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw StateError('Failed to encode RepaintBoundary image as PNG.');
      }
      return byteData.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  }

  @override
  Future<void> sharePng({
    required Uint8List pngBytes,
    required String fileName,
    required String text,
  }) async {
    final file = XFile.fromData(
      pngBytes,
      mimeType: 'image/png',
      name: fileName,
    );
    await SharePlus.instance.share(ShareParams(files: [file], text: text));
  }

  @override
  Future<void> shareTextFile({
    required String content,
    required String fileName,
    required String mimeType,
    required String subject,
  }) async {
    final file = XFile.fromData(
      Uint8List.fromList(content.codeUnits),
      mimeType: mimeType,
      name: fileName,
    );
    await SharePlus.instance.share(
      ShareParams(files: [file], subject: subject),
    );
  }
}

final shareCardExporterProvider = Provider<ShareCardExporter>((ref) {
  return const DefaultShareCardExporter();
});
