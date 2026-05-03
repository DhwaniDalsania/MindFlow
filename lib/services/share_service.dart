import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:saver_gallery/saver_gallery.dart';
import 'package:permission_handler/permission_handler.dart';

class ShareService {
  /// Captures the widget tree under [key] as a PNG image.
  static Future<Uint8List?> captureCard(GlobalKey key) async {
    try {
      final boundary =
          key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      debugPrint('ShareService capture error: $e');
      return null;
    }
  }

  /// Saves captured card to device gallery.
  static Future<bool> saveToGallery(GlobalKey key) async {
    // Request permission first
    if (Platform.isAndroid) {
      final status = await Permission.storage.request();
      if (!status.isGranted) return false;
    } else if (Platform.isIOS) {
      final status = await Permission.photosAddOnly.request();
      if (!status.isGranted) return false;
    }

    final bytes = await captureCard(key);
    if (bytes == null) return false;
    final name = 'mindflow_plan_${DateTime.now().millisecondsSinceEpoch}';
    final result = await SaverGallery.saveImage(
      bytes,
      quality: 95,
      fileName: name,
      androidRelativePath: 'Pictures/MindFlow',
      skipIfExists: false,
    );
    return result.isSuccess;
  }

  /// Shares captured card via system share sheet.
  static Future<void> shareCard(GlobalKey key) async {
    final bytes = await captureCard(key);
    if (bytes == null) return;
    final dir = await getTemporaryDirectory();
    final file = File(
        '${dir.path}/mindflow_plan_${DateTime.now().millisecondsSinceEpoch}.png');
    await file.writeAsBytes(bytes);
    await Share.shareXFiles(
      [XFile(file.path)],
      subject: 'My MindFlow AI Plan ✨',
    );
  }
}
