import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router/app_router.dart';
import 'providers/theme_provider.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:window_manager/window_manager.dart';
import 'services/auth_service.dart';
import 'services/tenant_service.dart';
import 'config/api_constants.dart';
import 'widgets/app_zoom_wrapper.dart';
import 'utils/web_platform.dart';

class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
        PointerDeviceKind.unknown,
      };
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    try {
      await windowManager.ensureInitialized();
    } catch (_) {}
  }
  if (kIsWeb && kDebugMode) {
    try {
      debugDefaultTargetPlatformOverride = getSafeWebPlatform();
    } catch (_) {}
  }
  PaintingBinding.instance.imageCache.maximumSize = 1000;
  PaintingBinding.instance.imageCache.maximumSizeBytes = 250 << 20; // 250 MB
  try {
    await dotenv.load(fileName: ".env");
  } catch (_) {}
  await ApiConstants.init();
  // On desktop native (EXE/macOS), clear prior runtime session so closing app requires login
  if (!kIsWeb) {
    await AuthService.logout();
  }
  runApp(const ProviderScope(child: SirfBillApp()));
}

class SirfBillApp extends ConsumerStatefulWidget {
  const SirfBillApp({super.key});

  @override
  ConsumerState<SirfBillApp> createState() => _SirfBillAppState();
}

class _SirfBillAppState extends ConsumerState<SirfBillApp> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(
      onExitRequested: () async {
        if (!kIsWeb) {
          await AuthService.logout();
        }
        return AppExitResponse.exit;
      },
      onDetach: () {
        if (!kIsWeb) {
          AuthService.logout();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);

    const noSwipePageTransitionsTheme = PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
      },
    );

    return ValueListenableBuilder<String>(
      valueListenable: TenantService.appTitleNotifier,
      builder: (context, appTitle, _) {
        return MaterialApp.router(
          title: appTitle,
      debugShowCheckedModeBanner: false,
      scrollBehavior: const AppScrollBehavior(),
      themeMode: themeMode,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8FAFC),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green, brightness: Brightness.light),
        cardColor: Colors.white,
        useMaterial3: true,
        pageTransitionsTheme: noSwipePageTransitionsTheme,
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 10,
        ),
      ),
      darkTheme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green, brightness: Brightness.dark),
        cardColor: const Color(0xFF1E293B),
        useMaterial3: true,
        pageTransitionsTheme: noSwipePageTransitionsTheme,
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 10,
        ),
      ),
          routerConfig: goRouter,
          builder: (context, child) =>
              child != null ? AppZoomWrapper(child: child) : const SizedBox.shrink(),
        );
      },
    );
  }
}
