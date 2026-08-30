import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'receipt.dart';

/// Renders a [Receipt] to a PNG raster so a failed USB print can fall back to
/// an image the user can save or share (and is the primary iOS path).
abstract interface class ReceiptImageExporter {
  Future<Uint8List> export(Receipt receipt, {int? widthPx});
}

/// Canvas-based exporter: draws the receipt lines onto an offscreen picture
/// without needing a live widget tree.
class CanvasReceiptImageExporter implements ReceiptImageExporter {
  const CanvasReceiptImageExporter();

  @override
  Future<Uint8List> export(Receipt receipt, {int? widthPx}) async {
    const double targetWidth = 560.0;
    const double margin = 24.0;
    const double lineHeight = 24.0;
    const double titleHeight = 40.0;

    final List<ReceiptLine> lines = receipt.lines;
    final double contentWidth = targetWidth - margin * 2;

    // Measure each line to compute the required height.
    final List<(TextPainter, ReceiptStyle)> painters = <(TextPainter, ReceiptStyle)>[];
    double totalHeight = margin * 2;
    for (final ReceiptLine line in lines) {
      if (line.style == ReceiptStyle.divider) {
        painters.add((_divider(contentWidth), ReceiptStyle.divider));
        totalHeight += lineHeight;
        continue;
      }
      final TextPainter tp = _paint(line, contentWidth, titleHeight);
      painters.add((tp, line.style));
      totalHeight += line.style == ReceiptStyle.title ? titleHeight : lineHeight;
    }
    totalHeight += lineHeight; // trailing feed

    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final ui.Canvas canvas = ui.Canvas(recorder);
    final ui.Paint bgPaint = ui.Paint()..color = const ui.Color(0xFFFFFFFF);
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, targetWidth, totalHeight),
      bgPaint,
    );

    double y = margin;
    for (final (TextPainter tp, ReceiptStyle style) in painters) {
      if (style == ReceiptStyle.divider) {
        final ui.Paint linePaint = ui.Paint()
          ..color = const ui.Color(0xFFE0E0E0)
          ..strokeWidth = 1;
        canvas.drawLine(
          ui.Offset(margin, y + lineHeight / 2),
          ui.Offset(targetWidth - margin, y + lineHeight / 2),
          linePaint,
        );
        y += lineHeight;
        continue;
      }
      final double h = style == ReceiptStyle.title ? titleHeight : lineHeight;
      tp.paint(canvas, ui.Offset(margin, y));
      y += h;
    }

    final ui.Picture picture = recorder.endRecording();
    final ui.Image image = await picture.toImage(targetWidth.toInt(), totalHeight.ceil());
    final ByteData? data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data == null) {
      throw const ReceiptImageException('Failed to encode the receipt image.');
    }
    return data.buffer.asUint8List();
  }

  TextPainter _paint(ReceiptLine line, double width, double titleHeight) {
    final double fontSize = line.style == ReceiptStyle.title ? 20 : 13;
    final FontWeight weight = line.style == ReceiptStyle.title || line.style == ReceiptStyle.bold
        ? FontWeight.w700
        : FontWeight.w400;
    final TextPainter tp = TextPainter(
      text: TextSpan(
        text: line.text,
        style: TextStyle(fontSize: fontSize, fontWeight: weight, color: const ui.Color(0xFF1B4332)),
      ),
      textDirection: TextDirection.ltr,
      textAlign: line.align == ReceiptAlign.right
          ? TextAlign.right
          : line.align == ReceiptAlign.center
              ? TextAlign.center
              : TextAlign.left,
    )..layout(maxWidth: width);
    return tp;
  }

  TextPainter _divider(double width) {
    return TextPainter(
      text: const TextSpan(text: ''),
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: width);
  }
}

class ReceiptImageException implements Exception {
  const ReceiptImageException(this.message);
  final String message;
  @override
  String toString() => 'ReceiptImageException: $message';
}
