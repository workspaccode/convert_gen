import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import '../models/design_token.dart';

/// Service to handle code and design system exports in multiple formats.
class ExportService {
  /// Exports a single generated Flutter widget to a .dart file.
  Future<void> exportSingleWidget({
    required String filePath,
    required String widgetCode,
  }) async {
    final file = File(filePath);
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }
    await file.writeAsString(widgetCode);
  }

  /// Formats DesignSystemTokens into a Flutter ThemeData Dart file content.
  String generateThemeDataCode(DesignSystemTokens tokens) {
    final colorsBuffer = StringBuffer();
    tokens.colors.forEach((key, hex) {
      final cleanHex = hex.replaceAll('#', '').toUpperCase();
      final varName = key.replaceAll('-', '_');
      colorsBuffer.writeln(
        '  static const Color $varName = Color(0xFF$cleanHex);',
      );
    });

    return '''
import 'package:flutter/material.dart';

/// Generated AppTheme for ${tokens.brandName} design system.
class AppTheme {
  AppTheme._();

  // Generated Colors
${colorsBuffer.toString()}

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: Color(0xFF${tokens.primaryColorHex.replaceAll('#', '').toUpperCase()}),
        surface: Colors.white,
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF${tokens.primaryColorHex.replaceAll('#', '').toUpperCase()}),
        surface: Color(0xFF0A0A0F),
      ),
    );
  }
}
''';
  }

  /// Formats DesignSystemTokens into standard CSS variables string.
  String generateCSSVariables(DesignSystemTokens tokens) {
    final buffer = StringBuffer();
    buffer.writeln(':root {');
    tokens.colors.forEach((key, hex) {
      buffer.writeln('  --color-$key: $hex;');
    });
    tokens.typography.forEach((key, size) {
      buffer.writeln('  --font-size-$key: ${size}px;');
    });
    tokens.spacing.forEach((key, val) {
      buffer.writeln('  --spacing-$key: ${val}px;');
    });
    tokens.borderRadius.forEach((key, val) {
      buffer.writeln('  --radius-$key: ${val}px;');
    });
    buffer.writeln('}');
    return buffer.toString();
  }

  /// Bundles generated code files, design assets, and metadata into a ZIP file.
  Future<void> exportZipBundle({
    required String zipDestinationPath,
    required List<Map<String, String>>
    widgetsCode, // List of { 'fileName': '...', 'code': '...' }
    DesignSystemTokens? designTokens,
  }) async {
    final archive = Archive();

    // 1. Add Widget Files
    final List<String> widgetClassNames = [];
    for (final widget in widgetsCode) {
      final fileName = widget['fileName']!;
      final code = widget['code']!;

      final cleanFileName = fileName.endsWith('.dart')
          ? fileName
          : '$fileName.dart';
      archive.addFile(
        ArchiveFile(
          'lib/widgets/$cleanFileName',
          code.length,
          utf8.encode(code),
        ),
      );

      // Extract class name
      final match = RegExp(
        r'class (\w+) extends StatelessWidget',
      ).firstMatch(code);
      if (match != null) {
        widgetClassNames.add(match.group(1)!);
      }
    }

    // 2. Add Export Index.dart (Barrel file)
    final indexBuffer = StringBuffer();
    for (final widget in widgetsCode) {
      final fileName = widget['fileName']!;
      final cleanFileName = fileName.endsWith('.dart')
          ? fileName
          : '$fileName.dart';
      indexBuffer.writeln('export \'widgets/$cleanFileName\';');
    }
    if (designTokens != null) {
      indexBuffer.writeln('export \'theme/app_theme.dart\';');
    }

    archive.addFile(
      ArchiveFile(
        'lib/index.dart',
        indexBuffer.toString().length,
        utf8.encode(indexBuffer.toString()),
      ),
    );

    // 3. Add Design System Tokens
    if (designTokens != null) {
      // Dart ThemeData
      final themeCode = generateThemeDataCode(designTokens);
      archive.addFile(
        ArchiveFile(
          'lib/theme/app_theme.dart',
          themeCode.length,
          utf8.encode(themeCode),
        ),
      );

      // CSS Variables
      final cssVars = generateCSSVariables(designTokens);
      archive.addFile(
        ArchiveFile(
          'design_system/variables.css',
          cssVars.length,
          utf8.encode(cssVars),
        ),
      );

      // JSON Tokens
      final jsonTokens = const JsonEncoder.withIndent(
        '  ',
      ).convert(designTokens.toJson());
      archive.addFile(
        ArchiveFile(
          'design_system/tokens.json',
          jsonTokens.length,
          utf8.encode(jsonTokens),
        ),
      );
    }

    // 4. Add pubspec snippets
    const pubspecSnippet = '''
# Add these dependencies to your pubspec.yaml file
dependencies:
  flutter:
    sdk: flutter
  # Generated widgets may require:
  cupertino_icons: ^1.0.8
''';
    archive.addFile(
      ArchiveFile(
        'pubspec_snippet.yaml',
        pubspecSnippet.length,
        utf8.encode(pubspecSnippet),
      ),
    );

    // 5. Save the Zip file
    final encoder = ZipEncoder();
    final zipBytes = encoder.encode(archive);

    final zipFile = File(zipDestinationPath);
    if (!zipFile.parent.existsSync()) {
      zipFile.parent.createSync(recursive: true);
    }
    await zipFile.writeAsBytes(zipBytes);
  }
}
