import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/theme_controller.dart';
import '../../data/models/habit.dart';
import '../../data/models/habit_category.dart';
import '../shared/category_visuals.dart';
import 'dashboard_controller.dart';
import 'widgets/activity_rings_painter.dart';
import 'widgets/animated_activity_rings.dart';
import 'widgets/habit_detail_sheet.dart';

/// Home dashboard (Task 6): animated activity rings + Pomodoro timer.
class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('PulseTrack'),
        actions: [
          IconButton(
            tooltip: 'Task board',
            icon: const Icon(Icons.checklist),
            onPressed: () => Get.toNamed(AppRoutes.tasks),
          ),
          Obx(
            () => IconButton(
              tooltip: 'Toggle theme',
              icon: Icon(
                themeController.themeMode.value == ThemeMode.dark
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
              ),
              onPressed: themeController.toggleTheme,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Column(
          children: [
            _RingsSection(themeController: themeController),
            const SizedBox(height: 32),
            const Divider(height: 1),
            const SizedBox(height: 24),
            const _PomodoroSection(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _RingsSection extends StatelessWidget {
  const _RingsSection({required this.themeController});

  final ThemeController themeController;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(
      id: 'rings',
      builder: (controller) {
        if (controller.isLoading) {
          return const SizedBox(
            height: 240,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        Habit? habitFor(HabitCategory c) {
          for (final h in controller.habits) {
            if (h.category == c) return h;
          }
          return null;
        }

        final categories = HabitCategory.values;
        final rings = [
          for (final c in categories)
            RingData(value: habitFor(c)?.completion ?? 0, color: c.color),
        ];

        return Column(
          children: [
            AnimatedActivityRings(
              rings: rings,
              onRingTap: (i) {
                final habit = habitFor(categories[i]);
                if (habit != null) showHabitDetailSheet(habit);
              },
            ),
            const SizedBox(height: 20),
            // Task 7 reflow: legend is a horizontal Row normally, but stacks
            // vertically once accessibility large-text is active.
            Obx(() {
              final large = themeController.fontScale.value.isLarge;
              final chips = [
                for (final c in categories)
                  _LegendChip(category: c, habit: habitFor(c)),
              ];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: large
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final chip in chips)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: chip,
                            ),
                        ],
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: chips,
                      ),
              );
            }),
          ],
        );
      },
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({required this.category, required this.habit});

  final HabitCategory category;
  final Habit? habit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = ((habit?.completion ?? 0) * 100).round();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(category.icon, size: 18, color: category.color),
        const SizedBox(width: 6),
        Text('${category.label}  $pct%', style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

class _PomodoroSection extends StatelessWidget {
  const _PomodoroSection();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;

    return Column(
      children: [
        Text('Focus', style: theme.textTheme.titleLarge),
        const SizedBox(height: 16),
        SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Obx(
                () => CustomPaint(
                  size: const Size.square(220),
                  painter: CountdownArcPainter(
                    fraction: controller.focusProgress,
                    color: color,
                    trackColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(
                    () => Text(
                      controller.formattedRemaining,
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                  Text('Pomodoro', style: theme.textTheme.bodySmall),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Obx(
              () => FilledButton.icon(
                onPressed: controller.isRunning.value
                    ? controller.pauseFocus
                    : controller.startFocus,
                icon: Icon(
                  controller.isRunning.value
                      ? Icons.pause
                      : Icons.play_arrow,
                ),
                label: Text(controller.isRunning.value ? 'Pause' : 'Start'),
              ),
            ),
            const SizedBox(width: 12),
            OutlinedButton.icon(
              onPressed: controller.resetFocus,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset'),
            ),
          ],
        ),
      ],
    );
  }
}
