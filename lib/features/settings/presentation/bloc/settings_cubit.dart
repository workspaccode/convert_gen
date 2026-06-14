import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/ai/ai_service.dart';
import '../../../../core/ai/model_manager.dart';
import '../../../../core/ai/llama_ffi.dart';

// States
abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsDownloading extends SettingsState {
  final double progress;
  const SettingsDownloading(this.progress);

  @override
  List<Object?> get props => [progress];
}

class SettingsLoaded extends SettingsState {
  final bool isModelPresent;
  final bool isFfiAvailable;
  final String modelPath;

  const SettingsLoaded({
    required this.isModelPresent,
    required this.isFfiAvailable,
    required this.modelPath,
  });

  @override
  List<Object?> get props => [isModelPresent, isFfiAvailable, modelPath];
}

class SettingsError extends SettingsState {
  final String message;
  const SettingsError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class SettingsCubit extends Cubit<SettingsState> {
  final ModelManager _modelManager;
  final AiService _aiService;

  SettingsCubit({ModelManager? modelManager, AiService? aiService})
    : _modelManager = modelManager ?? ModelManager(),
      _aiService = aiService ?? AiService(),
      super(SettingsInitial());

  /// Loads the current configuration and checks model status.
  Future<void> loadSettings() async {
    emit(SettingsLoading());
    try {
      _aiService.initialize();
      final isPresent = await _modelManager.isModelPresent();
      final isFfi = LlamaFFI.isAvailable;
      final path = await _modelManager.getModelPath();

      emit(
        SettingsLoaded(
          isModelPresent: isPresent,
          isFfiAvailable: isFfi,
          modelPath: path,
        ),
      );
    } catch (e) {
      emit(SettingsError('Failed to load settings: ${e.toString()}'));
    }
  }

  /// Triggers local GGUF model download.
  Future<void> downloadModel() async {
    emit(const SettingsDownloading(0.0));
    try {
      await _modelManager.downloadModel(
        onProgress: (progress) {
          emit(SettingsDownloading(progress));
        },
      );
      await loadSettings();
    } catch (e) {
      emit(SettingsError('Failed to download model: ${e.toString()}'));
      await loadSettings();
    }
  }

  /// Deletes the local GGUF model file.
  Future<void> deleteModel() async {
    emit(SettingsLoading());
    try {
      await _modelManager.deleteModel();
      await loadSettings();
    } catch (e) {
      emit(SettingsError('Failed to delete model: ${e.toString()}'));
      await loadSettings();
    }
  }
}
