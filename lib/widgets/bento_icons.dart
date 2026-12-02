import 'package:flutter/material.dart';

enum BentoGlyphKind {
  food,
  document,
  coffee,
  medicine,
  package,
  route,
  leaf,
}

/// Custom monoline geometric vector icons (1.5px uniform stroke) designed for
/// Hairline Precision Bento — avoiding generic template pastel badges.
class BentoGlyphIcon extends StatelessWidget {
  final BentoGlyphKind kind;
  final double size;
  final Color color;
  final double strokeWidth;

  const BentoGlyphIcon({
    super.key,
    required this.kind,
    this.size = 18,
    this.color = const Color(0xFF18181B),
    this.strokeWidth = 1.6,
  });

  factory BentoGlyphIcon.forCategory(
    String category, {
    Key? key,
    double size = 14,
    Color color = const Color(0xFF18181B),
  }) {
    final lower = category.toLowerCase();
    final BentoGlyphKind resolved;
    if (lower.contains('kantin') || lower.contains('makan')) {
      resolved = BentoGlyphKind.food;
    } else if (lower.contains('atk') ||
        lower.contains('dokumen') ||
        lower.contains('print')) {
      resolved = BentoGlyphKind.document;
    } else if (lower.contains('kafe') ||
        lower.contains('minuman') ||
        lower.contains('kopi')) {
      resolved = BentoGlyphKind.coffee;
    } else if (lower.contains('obat') || lower.contains('apotek')) {
      resolved = BentoGlyphKind.medicine;
    } else {
      resolved = BentoGlyphKind.package;
    }
    return BentoGlyphIcon(
      key: key,
      kind: resolved,
      size: size,
      color: color,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _BentoGlyphPainter(
        kind: kind,
        color: color,
        strokeWidth: strokeWidth,
      ),
    );
  }
}

class _BentoGlyphPainter extends CustomPainter {
  final BentoGlyphKind kind;
  final Color color;
  final double strokeWidth;

  const _BentoGlyphPainter({
    required this.kind,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final s = size.width;
    final u = s / 24.0;

    switch (kind) {
      case BentoGlyphKind.food:
        // Geometric bowl + rim + minimal steam arc
        canvas.drawLine(Offset(3 * u, 11 * u), Offset(21 * u, 11 * u), paint);
        final bowl = Path()
          ..moveTo(4.5 * u, 11 * u)
          ..cubicTo(4.5 * u, 17 * u, 8 * u, 19.5 * u, 12 * u, 19.5 * u)
          ..cubicTo(16 * u, 19.5 * u, 19.5 * u, 17 * u, 19.5 * u, 11 * u);
        canvas.drawPath(bowl, paint);
        canvas.drawLine(Offset(9 * u, 20.5 * u), Offset(15 * u, 20.5 * u), paint);
        canvas.drawLine(Offset(9 * u, 5 * u), Offset(9 * u, 8 * u), paint);
        canvas.drawLine(Offset(15 * u, 5 * u), Offset(15 * u, 8 * u), paint);
        break;

      case BentoGlyphKind.document:
        // Precision folded document sheet with crisp corner & ruled lines
        final doc = Path()
          ..moveTo(6 * u, 3 * u)
          ..lineTo(14.5 * u, 3 * u)
          ..lineTo(19 * u, 7.5 * u)
          ..lineTo(19 * u, 21 * u)
          ..lineTo(6 * u, 21 * u)
          ..close();
        canvas.drawPath(doc, paint);
        final fold = Path()
          ..moveTo(14.5 * u, 3 * u)
          ..lineTo(14.5 * u, 7.5 * u)
          ..lineTo(19 * u, 7.5 * u);
        canvas.drawPath(fold, paint);
        canvas.drawLine(Offset(9 * u, 12 * u), Offset(15.5 * u, 12 * u), paint);
        canvas.drawLine(Offset(9 * u, 16 * u), Offset(13.5 * u, 16 * u), paint);
        break;

      case BentoGlyphKind.coffee:
        // Minimalist geometric takeaway cup with lid & sleeve
        canvas.drawLine(Offset(5 * u, 7 * u), Offset(19 * u, 7 * u), paint);
        final lid = Path()
          ..moveTo(7 * u, 7 * u)
          ..lineTo(8.5 * u, 4 * u)
          ..lineTo(15.5 * u, 4 * u)
          ..lineTo(17 * u, 7 * u);
        canvas.drawPath(lid, paint);
        final cup = Path()
          ..moveTo(6.5 * u, 7 * u)
          ..lineTo(8.2 * u, 20.5 * u)
          ..lineTo(15.8 * u, 20.5 * u)
          ..lineTo(17.5 * u, 7 * u);
        canvas.drawPath(cup, paint);
        canvas.drawLine(Offset(7.6 * u, 13 * u), Offset(16.4 * u, 13 * u), paint);
        break;

      case BentoGlyphKind.medicine:
        // Framed precision medical cross inside rounded square
        final frame = RRect.fromRectAndRadius(
          Rect.fromLTWH(3.5 * u, 3.5 * u, 17 * u, 17 * u),
          Radius.circular(4.5 * u),
        );
        canvas.drawRRect(frame, paint);
        canvas.drawLine(Offset(12 * u, 8 * u), Offset(12 * u, 16 * u), paint);
        canvas.drawLine(Offset(8 * u, 12 * u), Offset(16 * u, 12 * u), paint);
        break;

      case BentoGlyphKind.package:
        // Precision cube parcel with top seam
        final box = RRect.fromRectAndRadius(
          Rect.fromLTWH(4 * u, 6.5 * u, 16 * u, 14 * u),
          Radius.circular(2.5 * u),
        );
        canvas.drawRRect(box, paint);
        canvas.drawLine(Offset(4 * u, 10.5 * u), Offset(20 * u, 10.5 * u), paint);
        canvas.drawLine(Offset(12 * u, 6.5 * u), Offset(12 * u, 10.5 * u), paint);
        final handle = Path()
          ..moveTo(9 * u, 6.5 * u)
          ..lineTo(9 * u, 4.5 * u)
          ..lineTo(15 * u, 4.5 * u)
          ..lineTo(15 * u, 6.5 * u);
        canvas.drawPath(handle, paint);
        break;

      case BentoGlyphKind.route:
        // Connected origin-to-destination route indicator
        canvas.drawCircle(Offset(6.5 * u, 6.5 * u), 2.3 * u, paint);
        canvas.drawCircle(Offset(17.5 * u, 17.5 * u), 2.3 * u, paint);
        final path = Path()
          ..moveTo(9 * u, 6.5 * u)
          ..lineTo(14.5 * u, 6.5 * u)
          ..quadraticBezierTo(17.5 * u, 6.5 * u, 17.5 * u, 9.5 * u)
          ..lineTo(17.5 * u, 15 * u);
        canvas.drawPath(path, paint);
        break;

      case BentoGlyphKind.leaf:
        // Geometric eco leaf with clean center stem
        final leaf = Path()
          ..moveTo(5.5 * u, 18.5 * u)
          ..cubicTo(5.5 * u, 10.5 * u, 10.5 * u, 5 * u, 19 * u, 5 * u)
          ..cubicTo(19 * u, 13.5 * u, 13.5 * u, 18.5 * u, 5.5 * u, 18.5 * u)
          ..close();
        canvas.drawPath(leaf, paint);
        canvas.drawLine(Offset(5.5 * u, 18.5 * u), Offset(13.5 * u, 10.5 * u), paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _BentoGlyphPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
