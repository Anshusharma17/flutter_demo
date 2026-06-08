import 'package:flutter/material.dart';

/// Animated completion checkmark (Task 3c) — a circular badge whose tick is
/// stroked on progressively as [progress] goes 0 -> 1.
class CheckmarkPainter extends CustomPainter {
  CheckmarkPainter({
    required this.progress,
    required this.color,
    required this.ringColor,
  });

  /// 0 = empty circle, 1 = filled circle with a fully-drawn check.
  final double progress;
  final Color color;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final p = progress.clamp(0.0, 1.0);

    // 1. Outline ring (always visible).
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..isAntiAlias = true
      ..color = ringColor;
    canvas.drawCircle(center, radius - 1, ring);

    // 2. Filled disc that scales in over the first 60% of the animation.
    final fillT = (p / 0.6).clamp(0.0, 1.0);
    if (fillT > 0) {
      final fill = Paint()
        ..style = PaintingStyle.fill
        ..isAntiAlias = true
        ..color = color;
      canvas.drawCircle(center, (radius - 1) * Curves.easeOut.transform(fillT),
          fill);
    }

    // 3. The tick, stroked on over the last 40%.
    final tickT = ((p - 0.6) / 0.4).clamp(0.0, 1.0);
    if (tickT <= 0) return;

    // Tick geometry in unit space, scaled to the badge.
    final a = Offset(size.width * 0.30, size.height * 0.52);
    final b = Offset(size.width * 0.44, size.height * 0.66);
    final c = Offset(size.width * 0.72, size.height * 0.36);

    final segment1 = (b - a).distance;
    final segment2 = (c - b).distance;
    final total = segment1 + segment2;
    final drawn = total * tickT;

    final path = Path()..moveTo(a.dx, a.dy);
    if (drawn <= segment1) {
      final t = segment1 == 0 ? 0.0 : drawn / segment1;
      path.lineTo(a.dx + (b.dx - a.dx) * t, a.dy + (b.dy - a.dy) * t);
    } else {
      path.lineTo(b.dx, b.dy);
      final t = segment2 == 0 ? 0.0 : (drawn - segment1) / segment2;
      path.lineTo(b.dx + (c.dx - b.dx) * t, b.dy + (c.dy - b.dy) * t);
    }

    final tick = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true
      ..color = Colors.white;
    canvas.drawPath(path, tick);
  }

  @override
  bool shouldRepaint(covariant CheckmarkPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.ringColor != ringColor;
}
