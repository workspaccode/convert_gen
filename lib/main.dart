import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:window_manager/window_manager.dart';
import 'app/router.dart';
import 'app/theme.dart';
import 'core/di/injection_container.dart' as di;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Dependency Injection setup
  await di.initDependencies();

  // 2. Desktop Window manager configuration (Min 1280x720, Default 1440x900)
  if (!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
    await windowManager.ensureInitialized();

    const WindowOptions windowOptions = WindowOptions(
      size: Size(1440, 900),
      minimumSize: Size(1280, 720),
      center: true,
      title: 'Brillance Desktop — UI Compiler Workbench',
      titleBarStyle: TitleBarStyle.normal,
    );

    await windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
  }

  // 3. Local notification setups for desktop notifications
  if (!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
    await localNotifier.setup(
      appName: 'Brillance Desktop',
      // Shortcut policy configuration on Windows
      shortcutPolicy: ShortcutPolicy.requireCreate,
    );
  }

  runApp(const BrillanceApp());
}

/// Root Widget running the GoRouter configuration and strict AppTheme.
class BrillanceApp extends StatelessWidget {
  const BrillanceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Brillance Desktop',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: router,
    );
  }
}
