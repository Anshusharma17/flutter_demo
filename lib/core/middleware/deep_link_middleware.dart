import 'package:flutter/widgets.dart' show RouteSettings;
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

/// Guards the deep-link target routes (Task 5).
///
/// If the app is locked when a deep link arrives, the requested route is stashed
/// in Hive and the user is redirected to auth. After a successful unlock,
/// `AuthController` reads `pendingDeepLink` back and resumes navigation to the
/// original target — so a notification tap survives the lock screen.
class DeepLinkMiddleware extends GetMiddleware {
  DeepLinkMiddleware({int priority = 1}) : super(priority: priority);

  @override
  RouteSettings? redirect(String? route) {
    final isUnlocked = Get.find<AuthService>().isUnlocked;
    if (!isUnlocked && route != null && route != AppRoutes.auth) {
      Get.find<StorageService>().pendingDeepLink = route;
      return const RouteSettings(name: AppRoutes.auth);
    }
    return null;
  }
}
