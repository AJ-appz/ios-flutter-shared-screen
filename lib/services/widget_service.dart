import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:home_widget/home_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../models/drawing_stroke.dart';

class WidgetService {
  static const String _canvasImageKey = 'canvas_image';
  static const String _lastUpdateKey = 'last_update';

  // Update the widget with current canvas image
  Future<void> updateWidget(List<DrawingStroke> strokes) async {
    try {
      // Generate canvas image
      final imageBytes = await _generateCanvasImage(strokes);

      if (imageBytes != null) {
        // Save image to shared location
        final directory = await getApplicationDocumentsDirectory();
        final imagePath = '${directory.path}/canvas_widget.png';
        final file = File(imagePath);
        await file.writeAsBytes(imageBytes);

        // Update widget data
        await HomeWidget.saveWidgetData(_canvasImageKey, imagePath);
        await HomeWidget.saveWidgetData(
          _lastUpdateKey,
          DateTime.now().millisecondsSinceEpoch.toString(),
        );

        // Request widget update
        await HomeWidget.updateWidget(
          name: 'CouplesCanvasWidget',
          iOSName: 'CouplesCanvasWidget',
        );
      }
    } catch (e) {
      print('Error updating widget: $e');
    }
  }

  // Generate a PNG image of the canvas
  Future<Uint8List?> _generateCanvasImage(List<DrawingStroke> strokes) async {
    try {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      final size = const Size(400, 400);

      // Draw background
      final paint = Paint()..color = Colors.white;
      canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);

      // Draw all strokes
      for (var stroke in strokes) {
        if (stroke.type == StrokeType.draw && stroke.points.length > 1) {
          final strokePaint = Paint()
            ..color = stroke.color
            ..strokeWidth = stroke.strokeWidth
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..style = PaintingStyle.stroke;

          for (int i = 0; i < stroke.points.length - 1; i++) {
            final p1 = stroke.points[i].toOffset();
            final p2 = stroke.points[i + 1].toOffset();

            // Scale points to fit widget size
            final scaledP1 = Offset(
              p1.dx * size.width / 400,
              p1.dy * size.height / 400,
            );
            final scaledP2 = Offset(
              p2.dx * size.width / 400,
              p2.dy * size.height / 400,
            );

            canvas.drawLine(scaledP1, scaledP2, strokePaint);
          }
        } else if (stroke.type == StrokeType.emoji &&
                   stroke.emoji != null &&
                   stroke.points.isNotEmpty) {
          // Draw emoji as text
          final textSpan = TextSpan(
            text: stroke.emoji,
            style: const TextStyle(fontSize: 32),
          );
          final textPainter = TextPainter(
            text: textSpan,
            textDirection: TextDirection.ltr,
          );
          textPainter.layout();

          final point = stroke.points.first.toOffset();
          final scaledPoint = Offset(
            point.dx * size.width / 400,
            point.dy * size.height / 400,
          );

          textPainter.paint(canvas, scaledPoint);
        }
      }

      final picture = recorder.endRecording();
      final image = await picture.toImage(
        size.width.toInt(),
        size.height.toInt(),
      );
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);

      return byteData?.buffer.asUint8List();
    } catch (e) {
      print('Error generating canvas image: $e');
      return null;
    }
  }

  // Initialize widget
  Future<void> initializeWidget() async {
    try {
      await HomeWidget.setAppGroupId('group.couplescanvas');
    } catch (e) {
      print('Error initializing widget: $e');
    }
  }
}
