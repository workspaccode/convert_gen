import 'package:go_router/go_router.dart';
import '../core/models/component_node.dart';
import '../features/canvas/presentation/screens/canvas_screen.dart';
import '../features/canvas_3d/presentation/screens/canvas_3d_screen.dart';
import '../features/design_system/presentation/screens/design_system_screen.dart';
import '../features/gallery/presentation/screens/gallery_screen.dart';
import '../features/import/presentation/screens/import_screen.dart';
import '../features/inspector/presentation/screens/inspector_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';

/// Central GoRouter configuration mapping application screens.
final GoRouter router = GoRouter(
  initialLocation: '/',
  routes: [
    // 1. Landing Drop Screen
    GoRoute(path: '/', builder: (context, state) => const ImportScreen()),

    // 2. Component Gallery Screen
    GoRoute(
      path: '/gallery',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>;
        final components = extra['components'] as List<ComponentNode>;
        final fileName = extra['fileName'] as String;
        final isSvg = extra['isSvg'] as bool;
        return GalleryScreen(
          components: components,
          fileName: fileName,
          isSvg: isSvg,
        );
      },
    ),

    // 3. Elements Inspector screen
    GoRoute(
      path: '/inspector',
      builder: (context, state) {
        final component = state.extra as ComponentNode;
        return InspectorScreen(component: component);
      },
    ),

    // 4. 2D Visual Canvas
    GoRoute(path: '/canvas', builder: (context, state) => const CanvasScreen()),

    // 5. 3D visual canvas
    GoRoute(
      path: '/canvas_3d',
      builder: (context, state) => const Canvas3DScreen(),
    ),

    // 6. Design System generator
    GoRoute(
      path: '/design_system',
      builder: (context, state) => const DesignSystemScreen(),
    ),

    // 7. Local AI & Engine Settings
    GoRoute(
      path: '/settings',
      builder: (context, state) => const SettingsScreen(),
    ),
  ],
);
