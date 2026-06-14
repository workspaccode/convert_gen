import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/models/design_token.dart';
import '../../../../core/services/design_system_service.dart';
import '../../../../core/services/export_service.dart';

// States
class DesignSystemState extends Equatable {
  final String brandName;
  final String primaryColorHex;
  final String preset;
  final DesignSystemTokens? tokens;
  final bool isLightPreview;
  final bool isRTLPreview;
  final String? exportMessage;

  const DesignSystemState({
    required this.brandName,
    required this.primaryColorHex,
    required this.preset,
    this.tokens,
    this.isLightPreview = false,
    this.isRTLPreview = false,
    this.exportMessage,
  });

  factory DesignSystemState.initial() {
    return const DesignSystemState(
      brandName: 'BrillianceApp',
      primaryColorHex: '#7C6AF7',
      preset: 'saas',
    );
  }

  DesignSystemState copyWith({
    String? brandName,
    String? primaryColorHex,
    String? preset,
    DesignSystemTokens? tokens,
    bool? isLightPreview,
    bool? isRTLPreview,
    String? exportMessage,
    bool clearExportMessage = false,
  }) {
    return DesignSystemState(
      brandName: brandName ?? this.brandName,
      primaryColorHex: primaryColorHex ?? this.primaryColorHex,
      preset: preset ?? this.preset,
      tokens: tokens ?? this.tokens,
      isLightPreview: isLightPreview ?? this.isLightPreview,
      isRTLPreview: isRTLPreview ?? this.isRTLPreview,
      exportMessage: clearExportMessage
          ? null
          : (exportMessage ?? this.exportMessage),
    );
  }

  @override
  List<Object?> get props => [
    brandName,
    primaryColorHex,
    preset,
    tokens,
    isLightPreview,
    isRTLPreview,
    exportMessage,
  ];
}

// Cubit
class DesignSystemCubit extends Cubit<DesignSystemState> {
  final ExportService _exportService;

  DesignSystemCubit({ExportService? exportService})
    : _exportService = exportService ?? ExportService(),
      super(DesignSystemState.initial()) {
    // Generate initial tokens automatically
    generateTokens();
  }

  /// Generates the design tokens.
  void generateTokens() {
    final generated = DesignSystemService.generate(
      brandName: state.brandName,
      primaryColorHex: state.primaryColorHex,
      preset: state.preset,
    );
    emit(state.copyWith(tokens: generated));
  }

  /// Updates brand name.
  void updateBrandName(String name) {
    emit(state.copyWith(brandName: name));
    generateTokens();
  }

  /// Updates primary color.
  void updatePrimaryColor(String hex) {
    emit(state.copyWith(primaryColorHex: hex));
    generateTokens();
  }

  /// Updates style preset.
  void updatePreset(String preset) {
    emit(state.copyWith(preset: preset));
    generateTokens();
  }

  /// Toggles between light and dark preview theme.
  void togglePreviewTheme() {
    emit(state.copyWith(isLightPreview: !state.isLightPreview));
  }

  /// Toggles between RTL and LTR preview direction.
  void togglePreviewRTL() {
    emit(state.copyWith(isRTLPreview: !state.isRTLPreview));
  }

  /// Exports tokens to a ZIP bundle at the specified path.
  Future<void> exportZipBundle(String zipPath) async {
    if (state.tokens == null) return;
    try {
      await _exportService.exportZipBundle(
        zipDestinationPath: zipPath,
        widgetsCode: [], // No widgets, exporting just design system tokens
        designTokens: state.tokens,
      );
      emit(
        state.copyWith(exportMessage: 'ZIP exported successfully to: $zipPath'),
      );
    } catch (e) {
      emit(state.copyWith(exportMessage: 'Export failed: ${e.toString()}'));
    }
  }

  /// Clears success/error export message.
  void clearExportMessage() {
    emit(state.copyWith(clearExportMessage: true));
  }
}
