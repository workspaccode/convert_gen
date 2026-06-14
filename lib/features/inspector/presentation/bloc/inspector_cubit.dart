import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/ai/ai_service.dart';
import '../../../../core/models/component_node.dart';
import '../../../../core/services/export_service.dart';

// States
class InspectorState extends Equatable {
  final ComponentNode component;
  final String generatedCode;
  final bool isGenerating;
  final bool isDarkPreview;
  final double leftPanelWidth;
  final double rightPanelWidth;
  final String? error;

  const InspectorState({
    required this.component,
    this.generatedCode = '',
    this.isGenerating = false,
    this.isDarkPreview = true,
    this.leftPanelWidth = 280.0,
    this.rightPanelWidth = 360.0,
    this.error,
  });

  InspectorState copyWith({
    ComponentNode? component,
    String? generatedCode,
    bool? isGenerating,
    bool? isDarkPreview,
    double? leftPanelWidth,
    double? rightPanelWidth,
    String? error,
    bool clearError = false,
  }) {
    return InspectorState(
      component: component ?? this.component,
      generatedCode: generatedCode ?? this.generatedCode,
      isGenerating: isGenerating ?? this.isGenerating,
      isDarkPreview: isDarkPreview ?? this.isDarkPreview,
      leftPanelWidth: leftPanelWidth ?? this.leftPanelWidth,
      rightPanelWidth: rightPanelWidth ?? this.rightPanelWidth,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => [
    component,
    generatedCode,
    isGenerating,
    isDarkPreview,
    leftPanelWidth,
    rightPanelWidth,
    error,
  ];
}

// Cubit
class InspectorCubit extends Cubit<InspectorState> {
  final AiService _aiService;
  final ExportService _exportService;

  InspectorCubit({
    required ComponentNode initialComponent,
    AiService? aiService,
    ExportService? exportService,
  }) : _aiService = aiService ?? AiService(),
       _exportService = exportService ?? ExportService(),
       super(InspectorState(component: initialComponent)) {
    // Automatically generate code on load
    triggerCodeGeneration();
  }

  /// Changes the selected component node.
  void selectComponent(ComponentNode component) {
    emit(state.copyWith(component: component, generatedCode: ''));
    triggerCodeGeneration();
  }

  /// Triggers local AI/Compiler code generation.
  Future<void> triggerCodeGeneration() async {
    emit(state.copyWith(isGenerating: true, clearError: true));
    try {
      final code = await _aiService.generate(state.component);
      emit(state.copyWith(generatedCode: code, isGenerating: false));
    } catch (e) {
      emit(
        state.copyWith(
          error: 'Generation failed: ${e.toString()}',
          isGenerating: false,
        ),
      );
    }
  }

  /// Updates the component styles locally and regenerates code.
  void updateStyles(ComponentStyles updatedStyles) {
    final updatedComponent = state.component.copyWith(styles: updatedStyles);
    emit(state.copyWith(component: updatedComponent));
    triggerCodeGeneration();
  }

  /// Updates the left panel width.
  void updateLeftPanelWidth(double width) {
    // Constrain panel width bounds
    final constrainedWidth = width.clamp(200.0, 450.0);
    emit(state.copyWith(leftPanelWidth: constrainedWidth));
  }

  /// Updates the right panel width.
  void updateRightPanelWidth(double width) {
    // Constrain panel width bounds
    final constrainedWidth = width.clamp(280.0, 600.0);
    emit(state.copyWith(rightPanelWidth: constrainedWidth));
  }

  /// Toggles between light and dark preview theme.
  void togglePreviewTheme() {
    emit(state.copyWith(isDarkPreview: !state.isDarkPreview));
  }

  /// Exports the generated code to a local .dart file.
  Future<bool> saveCodeToFile(String destinationPath) async {
    if (state.generatedCode.isEmpty) return false;
    try {
      await _exportService.exportSingleWidget(
        filePath: destinationPath,
        widgetCode: state.generatedCode,
      );
      return true;
    } catch (e) {
      emit(state.copyWith(error: 'Save failed: ${e.toString()}'));
      return false;
    }
  }
}
