import 'package:flutter/widgets.dart' show RouteSettings;
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';

/// Route guard (Task 1). Runs on every navigation; if the app is not unlocked
/// it rewrites the target to the auth screen.
///
/// Reads [AuthService] (a permanent service) rather than AuthController because
/// `redirect` fires before the target route's binding has created its
/// controller.
class AuthMiddleware extends GetMiddleware {
  AuthMiddleware({int priority = 2}) : super(priority: priority);

  @override
  RouteSettings? redirect(String? route) {
    final isUnlocked = Get.find<AuthService>().isUnlocked;
    if (!isUnlocked && route != AppRoutes.auth) {
      return const RouteSettings(name: AppRoutes.auth);
    }
    return null;
  }
}
