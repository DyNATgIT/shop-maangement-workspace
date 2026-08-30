import 'dart:convert';
import 'dart:typed_data';

import 'receipt.dart';

/// Builds ESC/POS byte sequences for 58mm/80mm thermal printers.
///
/// Uses a conservative command set (init, justify, emphasis, character size,
/// feed, cut) that the wide variety of ESC/POS-compatible printers
/// (including the TVS RP 3200 Lite) understand.
class EscPosReceiptBuilder {
  const EscPosReceiptBuilder();

  /// Approximate characters per line for centering/alignment estimates.
  int lineWidthFor(String size) =>
      size == '58mm' ? 32 : 42;

  Uint8List build(Receipt receipt) {
    final BytesBuilder out = BytesBuilder();
    out.add(const <int>[0x1B, 0x40]); // Initialize printer.

    for (final ReceiptLine line in receipt.lines) {
      if (line.style == ReceiptStyle.divider) {
        out.add(const <int>[0x0A]);
        continue;
      }
      out.add(_justify(line.align));
      out.add(_emphasis(line.style));
      out.add(_size(line.style));
      out.add(utf8.encode(_pad(line)));
      out.add(const <int>[0x0A]);
      out.add(const <int>[0x1B, 0x45, 0x00]); // reset emphasis
      out.add(const <int>[0x1D, 0x21, 0x00]); // reset size
    }

    out.add(const <int>[0x1B, 0x64, 0x04]); // feed 4 lines
    out.add(const <int>[0x1D, 0x56, 0x42, 0x00]); // partial cut
    out.add(const <int>[0x1B, 0x40]); // re-init for next job

    return out.takeBytes();
  }

  List<int> _justify(ReceiptAlign align) {
    final int n = switch (align) {
      ReceiptAlign.left => 0,
      ReceiptAlign.center => 1,
      ReceiptAlign.right => 2,
    };
    return <int>[0x1B, 0x61, n];
  }

  List<int> _emphasis(ReceiptStyle style) {
    final bool bold =
        style == ReceiptStyle.bold || style == ReceiptStyle.title || style == ReceiptStyle.header;
    return bold ? const <int>[0x1B, 0x45, 0x01] : const <int>[0x1B, 0x45, 0x00];
  }

  List<int> _size(ReceiptStyle style) {
    // 0x10 = double height (title), 0x00 = normal.
    return style == ReceiptStyle.title
        ? const <int>[0x1D, 0x21, 0x10]
        : const <int>[0x1D, 0x21, 0x00];
  }

  /// Centers a line by padding with spaces (helps printers with weak justify).
  String _pad(ReceiptLine line) {
    if (line.align == ReceiptAlign.center) {
      final int width = lineWidthFor('80mm');
      final int pad = (width - line.text.length) ~/ 2;
      if (pad > 0) {
        return '${' ' * pad}${line.text}';
      }
    }
    return line.text;
  }
}
