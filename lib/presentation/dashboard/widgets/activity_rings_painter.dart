import 'dart:math' as math;

import 'package:flutter/material.dart';

/// One ring's data: a 0..1 fill and its colour.
class RingData {
  const RingData({required this.value, required this.color});
  final double value;
  final Color color;
}

/// Apple-Watch-style concentric activity rings (Task 6), drawn entirely with
/// [CustomPainter] — no SVG, no chart package.
///
/// [animation] (0..1) scales every ring's sweep so they grow from empty on
/// first load when driven by an AnimationController + CurvedAnimation.
class ActivityRingsPainter extends CustomPainter {
  ActivityRingsPainter({
    required this.rings,
    required this.animation,
    required this.trackColor,
    this.strokeWidth = 18,
    this.gap = 6,
  }) : super(repaint: animation);

  /// Outermost ring first.
  final List<RingData> rings;
  final Animation<double> animation;
  final Color trackColor;
  final double strokeWidth;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final outerRadius = size.shortestSide / 2 - strokeWidth / 2;
    const startAngle = -math.pi / 2; // 12 o'clock

    for (var i = 0; i < rings.length; i++) {
      final radius = outerRadius - i * (strokeWidth + gap);
      if (radius <= 0) continue;
      final rect = Rect.fromCircle(center: center, radius: radius);

      // Background track.
      final track = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = trackColor;
      canvas.drawArc(rect, 0, 2 * math.pi, false, track);

      // Value arc (animated).
      final sweep = 2 * math.pi * rings[i].value.clamp(0.0, 1.0) *
          animation.value.clamp(0.0, 1.0);
      if (sweep <= 0) continue;
      final value = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          startAngle: startAngle,
          endAngle: startAngle + 2 * math.pi,
          colors: [
            rings[i].color.withValues(alpha: 0.6),
            rings[i].color,
          ],
        ).createShader(rect);
      canvas.drawArc(rect, startAngle, sweep, false, value);
    }
  }

  @override
  bool shouldRepaint(covariant ActivityRingsPainter old) =>
      old.rings != rings ||
      old.trackColor != trackColor ||
      old.strokeWidth != strokeWidth;
}

/// Circular countdown arc for the Pomodoro timer (Task 6). [fraction] is the
/// elapsed portion (0 = full time remaining, 1 = done).
class CountdownArcPainter extends CustomPainter {
  CountdownArcPainter({
    required this.fraction,
    required this.color,
    required this.trackColor,
    this.strokeWidth = 12,
  });

  final double fraction;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - strokeWidth / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);
    const start = -math.pi / 2;

    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawArc(rect, 0, 2 * math.pi, false, track);

    final remaining = (1 - fraction.clamp(0.0, 1.0)) * 2 * math.pi;
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, start, remaining, false, arc);
  }

  @override
  bool shouldRepaint(covariant CountdownArcPainter old) =>
      old.fraction != fraction ||
      old.color != color ||
      old.trackColor != trackColor;
}
