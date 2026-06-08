import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Animated PIN entry indicator (Task 1) — drawn entirely with [CustomPainter].
///
/// * A freshly-filled dot "pops" (scale overshoot then settle).
/// * On a wrong PIN ([errorTick] changes) the whole row shakes horizontally.
class PinDots extends StatefulWidget {
  const PinDots({
    super.key,
    required this.length,
    required this.filled,
    required this.errorTick,
  });

  final int length;
  final int filled;

  /// Bump this to trigger the shake animation.
  final int errorTick;

  @override
  State<PinDots> createState() => _PinDotsState();
}

class _PinDotsState extends State<PinDots> with TickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  @override
  void didUpdateWidget(covariant PinDots oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filled > oldWidget.filled) {
      _pop.forward(from: 0);
    }
    if (widget.errorTick != oldWidget.errorTick) {
      _shake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pop.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: Listenable.merge([_pop, _shake]),
      builder: (context, _) {
        // Damped sine for a natural shake.
        final shakeOffset =
            math.sin(_shake.value * math.pi * 4) * (1 - _shake.value) * 12;
        return SizedBox(
          height: 40,
          width: 220,
          child: CustomPaint(
            painter: _PinDotsPainter(
              total: widget.length,
              filled: widget.filled,
              popProgress: _pop.value,
              shake: shakeOffset,
              fillColor: scheme.primary,
              emptyColor: scheme.outline,
            ),
          ),
        );
      },
    );
  }
}

class _PinDotsPainter extends CustomPainter {
  _PinDotsPainter({
    required this.total,
    required this.filled,
    required this.popProgress,
    required this.shake,
    required this.fillColor,
    required this.emptyColor,
  });

  final int total;
  final int filled;
  final double popProgress;
  final double shake;
  final Color fillColor;
  final Color emptyColor;

  @override
  void paint(Canvas canvas, Size size) {
    const baseRadius = 9.0;
    final spacing = size.width / (total + 1);
    final cy = size.height / 2;

    for (var i = 0; i < total; i++) {
      final cx = spacing * (i + 1) + shake;
      final isFilled = i < filled;
      final isNewest = isFilled && i == filled - 1;

      // Overshoot curve: 1 -> 1.4 -> 1 as popProgress goes 0 -> 1.
      var radius = baseRadius;
      if (isNewest) {
        final overshoot = math.sin(popProgress * math.pi) * 0.4;
        radius = baseRadius * (1 + overshoot);
      }

      final paint = Paint()
        ..isAntiAlias = true
        ..style = isFilled ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..color = isFilled ? fillColor : emptyColor;

      canvas.drawCircle(Offset(cx, cy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PinDotsPainter old) =>
      old.filled != filled ||
      old.popProgress != popProgress ||
      old.shake != shake ||
      old.fillColor != fillColor ||
      old.emptyColor != emptyColor;
}
