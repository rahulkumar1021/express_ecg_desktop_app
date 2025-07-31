import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/services.dart' show rootBundle;

class GraphHelperService {
  // Load bitmap from assets (equivalent to getBitmapFromAssets)
  Future<ui.Image> _getBitmapFromAssets(String assetPath) async {
    final ByteData data = await rootBundle.load(assetPath);
    final Uint8List bytes = data.buffer.asUint8List();
    final ui.Codec codec = await ui.instantiateImageCodec(bytes);
    final ui.FrameInfo frameInfo = await codec.getNextFrame();
    return frameInfo.image;
  }

  // Overlay two images (equivalent to overlayBitmaps)
  Future<ui.Image> _overlayImages(
      ui.Image backgroundImage, ui.Image overlayImage) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final ui.Canvas canvas = ui.Canvas(recorder);

    // Draw background image
    canvas.drawImage(backgroundImage, ui.Offset.zero, ui.Paint());

    // Draw overlay image on top
    canvas.drawImage(overlayImage, ui.Offset.zero, ui.Paint());

    final ui.Picture picture = recorder.endRecording();
    return await picture.toImage(backgroundImage.width, backgroundImage.height);
  }

  // Convert ui.Image to base64 (equivalent to convertBitmapToBase64)
  Future<String> _convertImageToBase64(ui.Image image) async {
    final ByteData? byteData =
        await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData != null) {
      return base64Encode(byteData.buffer.asUint8List());
    }
    throw Exception('Failed to convert image to base64');
  }

  // Main function equivalent to mergeWithGraph
  Future<String> base64ToImage(String imageBase) async {
    try {
      // Load background image from assets
      final ui.Image bgGraph = await _getBitmapFromAssets(
          'assets/web/images/bg_graph_full_size.png');

      // Decode base64 string to bytes
      final Uint8List decodedPngGraph =
          base64Decode(imageBase.replaceAll('data:image/png;base64,', ''));

      // Create image from decoded bytes
      final ui.Codec codec = await ui.instantiateImageCodec(decodedPngGraph);
      final ui.FrameInfo frameInfo = await codec.getNextFrame();
      final ui.Image pngGraphImage = frameInfo.image;

      // Overlay the images
      final ui.Image overlayedImage =
          await _overlayImages(bgGraph, pngGraphImage);

      // Convert result to base64
      return await _convertImageToBase64(overlayedImage);
    } catch (e) {
      throw Exception('Error processing image: $e');
    }
  }
}
