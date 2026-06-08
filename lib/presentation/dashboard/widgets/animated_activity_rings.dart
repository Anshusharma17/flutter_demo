import 'package:flutter/material.dart';

import 'activity_rings_painter.dart';

/// Wraps [ActivityRingsPainter] with the entry animation (AnimationController +
/// CurvedAnimation, per Task 6) and ring-band tap hit-testing.
class AnimatedActivityRings extends StatefulWidget {
  const AnimatedActivityRings({
    super.key,
    required this.rings,
    required this.onRingTap,
    this.size = 240,
    this.strokeWidth = 20,
    this.gap = 6,
  });

  final List<RingData> rings;

  /// Called with the index of the tapped ring (0 = outermost).
  final ValueChanged<int> onRingTap;
  final double size;
  final double strokeWidth;
  final double gap;

  @override
  State<AnimatedActivityRings> createState() => _AnimatedActivityRingsState();
}

class _AnimatedActivityRingsState extends State<AnimatedActivityRings>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  late final Animation<double> _curved = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap(TapUpDetails details) {
    final center = Offset(widget.size / 2, widget.size / 2);
    final distance = (details.localPosition - center).distance;
    final outerRadius = widget.size / 2 - widget.strokeWidth / 2;

    for (var i = 0; i < widget.rings.length; i++) {
      final radius = outerRadius - i * (widget.strokeWidth + widget.gap);
      final inner = radius - widget.strokeWidth / 2;
      final outer = radius + widget.strokeWidth / 2;
      if (distance >= inner && distance <= outer) {
        widget.onRingTap(i);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapUp: _handleTap,
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: ActivityRingsPainter(
          rings: widget.rings,
          animation: _curved,
          trackColor:
              Theme.of(context).colorScheme.surfaceContainerHighest,
          strokeWidth: widget.strokeWidth,
          gap: widget.gap,
        ),
      ),
    );
  }
}
