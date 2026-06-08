import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import '../../../data/models/task.dart';
import '../../shared/category_visuals.dart';
import 'checkmark_painter.dart';

/// A habit card with hand-rolled gesture physics (Task 3).
///
/// * Swipe right → the card follows the finger, then springs back to rest using
///   a real [SpringSimulation] (the `Dismissible` widget is forbidden by the
///   brief). Dragging past a threshold marks the task complete.
/// * Tap → marks complete, animating the [CheckmarkPainter] tick.
///
/// Drag-to-reorder is handled by the parent `ReorderableListView` (long-press).
class SpringTaskCard extends StatefulWidget {
  const SpringTaskCard({
    super.key,
    required this.task,
    required this.onComplete,
  });

  final Task task;
  final VoidCallback onComplete;

  @override
  State<SpringTaskCard> createState() => _SpringTaskCardState();
}

class _SpringTaskCardState extends State<SpringTaskCard>
    with TickerProviderStateMixin {
  /// Unbounded so the spring can briefly overshoot past its rest value of 0.
  late final AnimationController _swing =
      AnimationController.unbounded(vsync: this);

  late final AnimationController _check = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    value: widget.task.isCompleted ? 1 : 0,
  );

  /// Drag distance (px) past which a release commits completion.
  static const double _completeThreshold = 88;
  double _maxDrag = 160;

  @override
  void didUpdateWidget(covariant SpringTaskCard old) {
    super.didUpdateWidget(old);
    if (widget.task.isCompleted != old.task.isCompleted) {
      widget.task.isCompleted ? _check.forward() : _check.reverse();
    }
  }

  @override
  void dispose() {
    _swing.dispose();
    _check.dispose();
    super.dispose();
  }

  void _onDragUpdate(DragUpdateDetails d) {
    _swing.stop();
    _swing.value = (_swing.value + d.delta.dx).clamp(0.0, _maxDrag);
  }

  void _onDragEnd(DragEndDetails d) {
    final crossed = _swing.value >= _completeThreshold;
    if (crossed && !widget.task.isCompleted) {
      widget.onComplete();
    }
    _springBackTo(0, d.primaryVelocity ?? 0);
  }

  /// Critically-ish damped spring back to [target]. [pixelVelocity] is the
  /// fling velocity in px/s; the simulation works in the same px units so the
  /// hand-off from the drag feels continuous.
  void _springBackTo(double target, double pixelVelocity) {
    final simulation = SpringSimulation(
      const SpringDescription(mass: 1, stiffness: 480, damping: 22),
      _swing.value,
      target,
      pixelVelocity,
    );
    _swing.animateWith(simulation);
  }

  void _onTap() {
    if (!widget.task.isCompleted) widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.task.category.color;
    return LayoutBuilder(
      builder: (context, constraints) {
        _maxDrag = constraints.maxWidth * 0.45;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _onTap,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          child: Stack(
            children: [
              Positioned.fill(
                child: _SwipeReveal(
                  swing: _swing,
                  threshold: _completeThreshold,
                  color: color,
                ),
              ),
              AnimatedBuilder(
                animation: _swing,
                builder: (context, child) => Transform.translate(
                  offset: Offset(_swing.value, 0),
                  child: child,
                ),
                child: _CardBody(
                  task: widget.task,
                  color: color,
                  check: _check,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CardBody extends StatelessWidget {
  const _CardBody({
    required this.task,
    required this.color,
    required this.check,
  });

  final Task task;
  final Color color;
  final Animation<double> check;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: color, width: 4)),
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: check,
            builder: (context, _) => SizedBox(
              width: 30,
              height: 30,
              child: CustomPaint(
                painter: CheckmarkPainter(
                  progress: check.value,
                  color: color,
                  ringColor: theme.colorScheme.outline,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                    color: task.isCompleted
                        ? theme.colorScheme.onSurfaceVariant
                        : theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  task.category.label,
                  style: theme.textTheme.bodySmall?.copyWith(color: color),
                ),
              ],
            ),
          ),
          Icon(Icons.drag_indicator,
              color: theme.colorScheme.outlineVariant),
        ],
      ),
    );
  }
}

/// The green "complete" affordance revealed behind the card while swiping.
class _SwipeReveal extends StatelessWidget {
  const _SwipeReveal({
    required this.swing,
    required this.threshold,
    required this.color,
  });

  final Animation<double> swing;
  final double threshold;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: swing,
      builder: (context, _) {
        final t = (swing.value / threshold).clamp(0.0, 1.0);
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18 * t),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          child: Transform.scale(
            scale: 0.6 + 0.4 * t,
            child: Icon(Icons.check_circle, color: color.withValues(alpha: t)),
          ),
        );
      },
    );
  }
}
