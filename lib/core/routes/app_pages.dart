import 'package:get/get.dart';

import '../../presentation/auth/auth_binding.dart';
import '../../presentation/auth/auth_view.dart';
import '../../presentation/dashboard/dashboard_binding.dart';
import '../../presentation/dashboard/dashboard_view.dart';
import '../../presentation/detail/focus_session_binding.dart';
import '../../presentation/detail/focus_session_view.dart';
import '../../presentation/detail/habit_detail_binding.dart';
import '../../presentation/detail/habit_detail_view.dart';
import '../../presentation/tasks/task_binding.dart';
import '../../presentation/tasks/task_board_view.dart';
import '../middleware/auth_middleware.dart';
import '../middleware/deep_link_middleware.dart';
import 'app_routes.dart';

/// Central route table (brief §3). Every screen pairs its view with its own
/// Binding; guarded routes attach the relevant middleware.
abstract final class AppPages {
  AppPages._();

  static final List<GetPage<dynamic>> routes = <GetPage<dynamic>>[
    GetPage(
      name: AppRoutes.auth,
      page: () => const AuthView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.tasks,
      page: () => const TaskBoardView(),
      binding: TaskBinding(),
      middlewares: [AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.habitDetail,
      page: () => const HabitDetailView(),
      binding: HabitDetailBinding(),
      // DeepLinkMiddleware (priority 1) stashes the link + guards; AuthMiddleware
      // (priority 2) is the generic lock. Lower priority runs first in GetX.
      middlewares: [DeepLinkMiddleware(), AuthMiddleware()],
    ),
    GetPage(
      name: AppRoutes.focusSession,
      page: () => const FocusSessionView(),
      binding: FocusSessionBinding(),
      middlewares: [DeepLinkMiddleware(), AuthMiddleware()],
    ),
  ];
}
