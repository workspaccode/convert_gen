import 'package:equatable/equatable.dart';

/// Represents a single design token (color, spacing, text style, etc.).
class DesignToken<T> extends Equatable {
  final String key;
  final String name;
  final T value;
  final String category;

  const DesignToken({
    required this.key,
    required this.name,
    required this.value,
    required this.category,
  });

  DesignToken<T> copyWith({
    String? key,
    String? name,
    T? value,
    String? category,
  }) {
    return DesignToken<T>(
      key: key ?? this.key,
      name: name ?? this.name,
      value: value ?? this.value,
      category: category ?? this.category,
    );
  }

  @override
  List<Object?> get props => [key, name, value, category];
}

/// Helper model for shadow settings since BoxShadow is a UI class.
class ShadowTokenDetails extends Equatable {
  final double offsetX;
  final double offsetY;
  final double blurRadius;
  final String colorHex;

  const ShadowTokenDetails({
    required this.offsetX,
    required this.offsetY,
    required this.blurRadius,
    required this.colorHex,
  });

  factory ShadowTokenDetails.fromJson(Map<String, dynamic> json) {
    return ShadowTokenDetails(
      offsetX: (json['offsetX'] as num).toDouble(),
      offsetY: (json['offsetY'] as num).toDouble(),
      blurRadius: (json['blurRadius'] as num).toDouble(),
      colorHex: json['colorHex'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'offsetX': offsetX,
      'offsetY': offsetY,
      'blurRadius': blurRadius,
      'colorHex': colorHex,
    };
  }

  @override
  List<Object?> get props => [offsetX, offsetY, blurRadius, colorHex];
}

/// Represents the complete generated Design System.
class DesignSystemTokens extends Equatable {
  final String brandName;
  final String primaryColorHex;
  final String presetName; // minimal, saas, corporate, mobile, ai

  // Design tokens grouped by categories
  final Map<String, String> colors; // e.g. 'primary-500': '#7C6AF7'
  final Map<String, double> typography; // e.g. 'heading-large': 32.0
  final Map<String, double> spacing; // e.g. 'spacing-medium': 16.0
  final Map<String, double> borderRadius; // e.g. 'radius-medium': 8.0
  final Map<String, List<ShadowTokenDetails>>
  shadows; // e.g. 'shadow-soft': [details]

  const DesignSystemTokens({
    required this.brandName,
    required this.primaryColorHex,
    required this.presetName,
    required this.colors,
    required this.typography,
    required this.spacing,
    required this.borderRadius,
    required this.shadows,
  });

  DesignSystemTokens copyWith({
    String? brandName,
    String? primaryColorHex,
    String? presetName,
    Map<String, String>? colors,
    Map<String, double>? typography,
    Map<String, double>? spacing,
    Map<String, double>? borderRadius,
    Map<String, List<ShadowTokenDetails>>? shadows,
  }) {
    return DesignSystemTokens(
      brandName: brandName ?? this.brandName,
      primaryColorHex: primaryColorHex ?? this.primaryColorHex,
      presetName: presetName ?? this.presetName,
      colors: colors ?? this.colors,
      typography: typography ?? this.typography,
      spacing: spacing ?? this.spacing,
      borderRadius: borderRadius ?? this.borderRadius,
      shadows: shadows ?? this.shadows,
    );
  }

  factory DesignSystemTokens.fromJson(Map<String, dynamic> json) {
    final colorsMap = Map<String, String>.from(json['colors'] as Map);

    final typographyMap = (json['typography'] as Map).map(
      (k, v) => MapEntry(k as String, (v as num).toDouble()),
    );

    final spacingMap = (json['spacing'] as Map).map(
      (k, v) => MapEntry(k as String, (v as num).toDouble()),
    );

    final radiusMap = (json['borderRadius'] as Map).map(
      (k, v) => MapEntry(k as String, (v as num).toDouble()),
    );

    final shadowsMap = (json['shadows'] as Map).map(
      (k, v) => MapEntry(
        k as String,
        (v as List)
            .map((e) => ShadowTokenDetails.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );

    return DesignSystemTokens(
      brandName: json['brandName'] as String,
      primaryColorHex: json['primaryColorHex'] as String,
      presetName: json['presetName'] as String,
      colors: colorsMap,
      typography: typographyMap,
      spacing: spacingMap,
      borderRadius: radiusMap,
      shadows: shadowsMap,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'brandName': brandName,
      'primaryColorHex': primaryColorHex,
      'presetName': presetName,
      'colors': colors,
      'typography': typography,
      'spacing': spacing,
      'borderRadius': borderRadius,
      'shadows': shadows.map(
        (k, v) => MapEntry(k, v.map((e) => e.toJson()).toList()),
      ),
    };
  }

  @override
  List<Object?> get props => [
    brandName,
    primaryColorHex,
    presetName,
    colors,
    typography,
    spacing,
    borderRadius,
    shadows,
  ];
}
