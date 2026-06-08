import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'focus_session_controller.dart';

class FocusSessionView extends GetView<FocusSessionController> {
  const FocusSessionView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Focus Session')),
      body: Obx(() {
        final session = controller.session.value;
        if (session == null) {
          return Center(
            child: Text('Session "${controller.sessionId}" not found'),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Pomodoro session', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 16),
              Text('Planned: ${session.plannedDuration.inMinutes} min'),
              Text('Started: ${session.startedAt}'),
              Text(session.isCompleted
                  ? 'Completed: ${session.completedAt}'
                  : 'In progress'),
              const SizedBox(height: 8),
              Text('Opened via deep link: id=${controller.sessionId}',
                  style: theme.textTheme.bodySmall),
            ],
          ),
        );
      }),
    );
  }
}
