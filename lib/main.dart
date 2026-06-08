import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'core/bindings/initial_binding.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'core/services/deep_link_service.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'data/seed_data.dart';
import 'presentation/sync/sync_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // StorageService is async (opens Hive boxes) so it must be ready before any
  // binding / route guard runs.
  final storage = await Get.putAsync<StorageService>(
    () => StorageService().init(),
  );
  await seedInitialData(storage);

  // Register the remaining permanent deps synchronously, before the first build.
  InitialBinding().dependencies();

  runApp(const PulseTrackApp());
}

class PulseTrackApp extends StatefulWidget {
  const PulseTrackApp({super.key});

  @override
  State<PulseTrackApp> createState() => _PulseTrackAppState();
}

class _PulseTrackAppState extends State<PulseTrackApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Start deep-link listening once the first frame is up (navigator exists).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.find<DeepLinkService>().init();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Background sync may have run while we were away — re-read its result.
      Get.find<SyncController>().refreshFromStorage();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();
    return GetMaterialApp(
      title: 'PulseTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeController.themeMode.value,
      initialRoute: AppRoutes.auth,
      getPages: AppPages.routes,
      // Task 7: drive text scaling from our native EventChannel buckets rather
      // than the ambient MediaQuery textScaler alone.
      builder: (context, child) {
        return Obx(() {
          final scale = themeController.fontScale.value.textScaleFactor;
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(textScaler: TextScaler.linear(scale)),
            child: child ?? const SizedBox.shrink(),
          );
        });
      },
    );
  }
}
