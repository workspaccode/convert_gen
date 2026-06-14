import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

/// Manages local AI GGUF model files (location, checks, download).
class ModelManager {
  final Dio _dio;

  static const String modelUrl =
      'https://huggingface.co/Qwen/Qwen2.5-Coder-1.5B-Instruct-GGUF/resolve/main/qwen2.5-coder-1.5b-instruct-q4_k_m.gguf';
  static const String modelFileName = 'qwen2.5-coder.gguf';

  ModelManager({Dio? dio}) : _dio = dio ?? Dio();

  /// Gets the path to the models directory in app support storage.
  Future<String> getModelDirectoryPath() async {
    final appSupportDir = await getApplicationSupportDirectory();
    final modelsDir = Directory('${appSupportDir.path}/models');
    if (!modelsDir.existsSync()) {
      modelsDir.createSync(recursive: true);
    }
    return modelsDir.path;
  }

  /// Gets the absolute path of the local model GGUF.
  Future<String> getModelPath() async {
    final dir = await getModelDirectoryPath();
    return '$dir/$modelFileName';
  }

  /// Checks if the model GGUF file is downloaded and present.
  Future<bool> isModelPresent() async {
    final path = await getModelPath();
    final file = File(path);
    return file.existsSync() &&
        file.lengthSync() >
            1024 * 1024 * 100; // >100MB to verify it downloaded fully
  }

  /// Downloads the model GGUF from Hugging Face with progress callbacks.
  Future<void> downloadModel({
    required Function(double progress) onProgress,
  }) async {
    final destinationPath = await getModelPath();

    // Use temporary file path during download to avoid partial loads
    final tempPath = '$destinationPath.tmp';

    try {
      await _dio.download(
        modelUrl,
        tempPath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = received / total;
            onProgress(progress);
          }
        },
      );

      // Rename tmp file on completion
      final tempFile = File(tempPath);
      if (tempFile.existsSync()) {
        tempFile.renameSync(destinationPath);
      }
    } catch (e) {
      // Clean up temp file on failure
      final tempFile = File(tempPath);
      if (tempFile.existsSync()) {
        tempFile.deleteSync();
      }
      rethrow;
    }
  }

  /// Deletes the local model GGUF file.
  Future<void> deleteModel() async {
    final path = await getModelPath();
    final file = File(path);
    if (file.existsSync()) {
      file.deleteSync();
    }
  }
}
