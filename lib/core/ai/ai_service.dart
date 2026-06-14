import 'dart:async';
import '../models/component_node.dart';
import 'llama_ffi.dart';
import 'model_manager.dart';
import 'prompt_builder.dart';
import 'fallback_compiler.dart';

/// Application service representing the local AI engine.
class AiService {
  final ModelManager _modelManager;

  AiService({ModelManager? modelManager})
    : _modelManager = modelManager ?? ModelManager();

  /// Initializes the FFI bindings.
  void initialize() {
    LlamaFFI.initialize();
  }

  /// Generates Flutter StatelessWidget code for a given ComponentNode.
  /// Enforces a 30-second timeout and falls back to the rule-based compiler.
  Future<String> generate(ComponentNode component) async {
    final modelPresent = await _modelManager.isModelPresent();
    final ffiAvailable = LlamaFFI.isAvailable;

    if (!modelPresent || !ffiAvailable) {
      // Fallback compiler trigger
      return FallbackCompiler.compile(component);
    }

    try {
      final modelPath = await _modelManager.getModelPath();
      final prompt = PromptBuilder.buildPromptWithExamples(component);

      // Enforce 30-second timeout on local inference
      return await LlamaFFI.generate(
        prompt: prompt,
        modelPath: modelPath,
      ).timeout(const Duration(seconds: 30));
    } catch (e) {
      // Fallback compiler trigger on any FFI execution failure
      return FallbackCompiler.compile(component);
    }
  }
}
