import 'package:get_it/get_it.dart';
import '../ai/ai_service.dart';
import '../ai/model_manager.dart';
import '../services/export_service.dart';
import '../services/file_service.dart';

final sl = GetIt.instance;

/// Initialize all core services and register them for dependency injection.
Future<void> initDependencies() async {
  // Services
  sl.registerLazySingleton<FileService>(() => FileService());
  sl.registerLazySingleton<ExportService>(() => ExportService());

  // AI
  sl.registerLazySingleton<ModelManager>(() => ModelManager());
  sl.registerLazySingleton<AiService>(
    () => AiService(modelManager: sl<ModelManager>()),
  );
}
