import 'package:flutter/material.dart';

/// Cold-start skeleton loader (Task 3) — a shimmer built from scratch (no
/// `shimmer` package) using an animated [LinearGradient] shader.
class TaskSkeletonList extends StatefulWidget {
  const TaskSkeletonList({super.key, this.itemCount = 6});

  final int itemCount;

  @override
  State<TaskSkeletonList> createState() => _TaskSkeletonListState();
}

class _TaskSkeletonListState extends State<TaskSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    final highlight = Theme.of(context).colorScheme.surface;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.itemCount,
      itemBuilder: (context, index) => AnimatedBuilder(
        animation: _shimmer,
        builder: (context, _) {
          return Container(
            height: 72,
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment(-1 - 2 * (1 - _shimmer.value), 0),
                end: Alignment(1 - 2 * (1 - _shimmer.value), 0),
                colors: [base, highlight, base],
                stops: const [0.35, 0.5, 0.65],
              ),
            ),
          );
        },
      ),
    );
  }
}
