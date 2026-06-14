import '../models/design_token.dart';

/// Local service to generate Design Token Systems based on primary colors and style presets.
class DesignSystemService {
  /// Generates complete DesignSystemTokens locally.
  static DesignSystemTokens generate({
    required String brandName,
    required String primaryColorHex,
    required String preset,
  }) {
    final colors = _generateColorScale(primaryColorHex);
    final typography = _generateTypographyScale(preset);
    final spacing = _generateSpacingScale();
    final radius = _generateRadiusScale(preset);
    final shadows = _generateShadowScale(preset, primaryColorHex);

    return DesignSystemTokens(
      brandName: brandName,
      primaryColorHex: primaryColorHex,
      presetName: preset,
      colors: colors,
      typography: typography,
      spacing: spacing,
      borderRadius: radius,
      shadows: shadows,
    );
  }

  /// Generates a 10-shade color scale (50-900) from a primary hex.
  static Map<String, String> _generateColorScale(String primaryHex) {
    final Map<String, String> scale = {};

    // Clean Hex
    final hex = primaryHex.replaceAll('#', '');
    if (hex.length != 6) {
      // Return default scale on invalid hex
      return {
        'primary-50': '#F3F2FF',
        'primary-100': '#E7E5FF',
        'primary-200': '#CFCBFF',
        'primary-300': '#A79FFF',
        'primary-400': '#8675FA',
        'primary-500': '#7C6AF7',
        'primary-600': '#644DF2',
        'primary-700': '#4F36DB',
        'primary-800': '#3E27BA',
        'primary-900': '#231280',
      };
    }

    final int r = int.parse(hex.substring(0, 2), radix: 16);
    final int g = int.parse(hex.substring(2, 4), radix: 16);
    final int b = int.parse(hex.substring(4, 6), radix: 16);

    // Helper to blend with white (factor: 0 = primary, 1 = white)
    String blendWhite(double factor) {
      final int newR = (r + (255 - r) * factor).round();
      final int newG = (g + (255 - g) * factor).round();
      final int newB = (b + (255 - b) * factor).round();
      return '#${_toHex(newR)}${_toHex(newG)}${_toHex(newB)}';
    }

    // Helper to blend with black (factor: 0 = primary, 1 = black)
    String blendBlack(double factor) {
      final int newR = (r * (1.0 - factor)).round();
      final int newG = (g * (1.0 - factor)).round();
      final int newB = (b * (1.0 - factor)).round();
      return '#${_toHex(newR)}${_toHex(newG)}${_toHex(newB)}';
    }

    scale['primary-50'] = blendWhite(0.95);
    scale['primary-100'] = blendWhite(0.85);
    scale['primary-200'] = blendWhite(0.65);
    scale['primary-300'] = blendWhite(0.45);
    scale['primary-400'] = blendWhite(0.20);
    scale['primary-500'] = '#$hex'; // Base primary color
    scale['primary-600'] = blendBlack(0.15);
    scale['primary-700'] = blendBlack(0.35);
    scale['primary-800'] = blendBlack(0.55);
    scale['primary-900'] = blendBlack(0.75);

    return scale;
  }

  static String _toHex(int val) {
    return val.clamp(0, 255).toRadixString(16).padLeft(2, '0').toUpperCase();
  }

  /// Generates a typography scale (font sizes) based on style presets.
  static Map<String, double> _generateTypographyScale(String preset) {
    switch (preset.toLowerCase()) {
      case 'minimal':
        return {
          'text-xs': 11.0,
          'text-sm': 13.0,
          'text-base': 15.0,
          'text-lg': 18.0,
          'text-xl': 22.0,
          'text-2xl': 26.0,
          'text-3xl': 32.0,
        };
      case 'mobile':
        return {
          'text-xs': 10.0,
          'text-sm': 12.0,
          'text-base': 14.0,
          'text-lg': 16.0,
          'text-xl': 20.0,
          'text-2xl': 24.0,
          'text-3xl': 28.0,
        };
      case 'ai':
        return {
          'text-xs': 12.0,
          'text-sm': 14.0,
          'text-base': 16.0,
          'text-lg': 20.0,
          'text-xl': 26.0,
          'text-2xl': 34.0,
          'text-3xl': 44.0,
        };
      case 'corporate':
      case 'saas':
      default:
        return {
          'text-xs': 12.0,
          'text-sm': 14.0,
          'text-base': 16.0,
          'text-lg': 18.0,
          'text-xl': 24.0,
          'text-2xl': 30.0,
          'text-3xl': 36.0,
        };
    }
  }

  /// Spacing scale sizes.
  static Map<String, double> _generateSpacingScale() {
    return {
      'spacing-xs': 4.0,
      'spacing-sm': 8.0,
      'spacing-md': 16.0,
      'spacing-lg': 24.0,
      'spacing-xl': 32.0,
      'spacing-2xl': 48.0,
    };
  }

  /// Radius scale based on presets (SaaS, Minimal, Corporate, Mobile, AI).
  static Map<String, double> _generateRadiusScale(String preset) {
    switch (preset.toLowerCase()) {
      case 'minimal':
        return {
          'radius-sm': 2.0,
          'radius-md': 4.0,
          'radius-lg': 6.0,
          'radius-full': 99.0,
        };
      case 'corporate':
        return {
          'radius-sm': 0.0,
          'radius-md': 2.0,
          'radius-lg': 4.0,
          'radius-full': 0.0,
        };
      case 'mobile':
        return {
          'radius-sm': 8.0,
          'radius-md': 16.0,
          'radius-lg': 24.0,
          'radius-full': 99.0,
        };
      case 'ai':
        return {
          'radius-sm': 12.0,
          'radius-md': 20.0,
          'radius-lg': 32.0,
          'radius-full': 99.0,
        };
      case 'saas':
      default:
        return {
          'radius-sm': 4.0,
          'radius-md': 8.0,
          'radius-lg': 12.0,
          'radius-full': 99.0,
        };
    }
  }

  /// Shadows preset.
  static Map<String, List<ShadowTokenDetails>> _generateShadowScale(
    String preset,
    String primaryHex,
  ) {
    return {
      'shadow-soft': [
        const ShadowTokenDetails(
          offsetX: 0,
          offsetY: 2,
          blurRadius: 8,
          colorHex: '#00000010',
        ),
      ],
      'shadow-medium': [
        const ShadowTokenDetails(
          offsetX: 0,
          offsetY: 4,
          blurRadius: 16,
          colorHex: '#0000001A',
        ),
      ],
      'shadow-hard': [
        const ShadowTokenDetails(
          offsetX: 0,
          offsetY: 8,
          blurRadius: 24,
          colorHex: '#0000002A',
        ),
      ],
    };
  }
}
