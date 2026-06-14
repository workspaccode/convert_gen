import 'package:convert_gen/core/models/component_node.dart';
import 'package:convert_gen/core/utils/string_extensions.dart';

/// Rule-based compiler that converts a ComponentNode to Flutter code.
/// Used when local AI model is missing or fails.
class FallbackCompiler {
  /// Compiles a ComponentNode to a Flutter class definition.
  static String compile(ComponentNode node) {
    final className = node.name.toPascalCase();
    final body = _compileNode(node, indent: '    ');

    return '''
import 'package:flutter/material.dart';

/// Compiled widget from component tree: ${node.name}
class $className extends StatelessWidget {
  const $className({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: $body,
    );
  }
}
''';
  }

  /// Recursively compiles a ComponentNode to widget instantiation strings.
  static String _compileNode(ComponentNode node, {String indent = ''}) {
    final styles = node.styles;

    // Extract padding
    String paddingCode = '';
    if (styles.padding != null) {
      paddingCode = 'padding: const EdgeInsets.all(${styles.padding}),\n';
    }

    // Extract margin
    String marginCode = '';
    if (styles.margin != null) {
      marginCode = 'margin: const EdgeInsets.all(${styles.margin}),\n';
    }

    // Colors mapping (using Theme.of(context) where possible, or parsing hex)
    String colorCode = '';
    if (styles.backgroundColor != null) {
      colorCode = 'color: ${_parseColorHex(styles.backgroundColor!)},\n';
    }

    // Border Radius mapping
    String decorationCode = '';
    if (styles.borderRadius != null ||
        styles.backgroundColor != null ||
        styles.borderColor != null) {
      final border = styles.borderColor != null
          ? 'border: Border.all(color: ${_parseColorHex(styles.borderColor!)}, width: ${styles.borderWidth ?? 1.0}),\n'
          : '';
      final radius = styles.borderRadius != null
          ? 'borderRadius: BorderRadius.circular(${styles.borderRadius}),\n'
          : '';
      final decColor = styles.backgroundColor != null
          ? 'color: ${_parseColorHex(styles.backgroundColor!)},\n'
          : '';

      decorationCode =
          'decoration: BoxDecoration(\n'
          '$decColor'
          '$radius'
          '$border'
          '),\n';
      // If we use decoration, we must remove direct 'color' attribute of Container
      colorCode = '';
    }

    // Compile child widgets
    String childrenCode = '';
    if (node.children.isNotEmpty) {
      final nextIndent = '$indent    ';
      final compiledChildren = node.children
          .map((c) => _compileNode(c, indent: nextIndent))
          .join(',\n$nextIndent');

      if (node.styles.flexDirection == 'row') {
        final mainAlign = _mapJustifyContent(node.styles.justifyContent);
        final crossAlign = _mapAlignItems(node.styles.alignItems);
        childrenCode =
            'child: Row(\n'
            '$indent  mainAxisAlignment: $mainAlign,\n'
            '$indent  crossAxisAlignment: $crossAlign,\n'
            '$indent  children: [\n'
            '$nextIndent$compiledChildren,\n'
            '$indent  ],\n'
            '$indent),\n';
      } else {
        // Default to Column layout
        final mainAlign = _mapJustifyContent(node.styles.justifyContent);
        final crossAlign = _mapAlignItems(node.styles.alignItems);
        childrenCode =
            'child: Column(\n'
            '$indent  mainAxisAlignment: $mainAlign,\n'
            '$indent  crossAxisAlignment: $crossAlign,\n'
            '$indent  children: [\n'
            '$nextIndent$compiledChildren,\n'
            '$indent  ],\n'
            '$indent),\n';
      }
    }

    // Compile specific widget types
    switch (node.type) {
      case ComponentType.button:
        final text = node.textContent ?? 'Button';
        final btnColor = styles.backgroundColor != null
            ? 'backgroundColor: ${_parseColorHex(styles.backgroundColor!)},\n'
            : '';
        final textColor = styles.textColor != null
            ? 'foregroundColor: ${_parseColorHex(styles.textColor!)},\n'
            : '';

        return 'FilledButton(\n'
            '$indent  onPressed: () {},\n'
            '$indent  style: FilledButton.styleFrom(\n'
            '$indent    $btnColor'
            '$indent    $textColor'
            '$indent  ),\n'
            '$indent  child: const Text(\'$text\'),\n'
            '$indent)';

      case ComponentType.input:
        final hintText = node.textContent ?? node.name;
        final radius = styles.borderRadius != null
            ? 'borderRadius: BorderRadius.circular(${styles.borderRadius}),\n'
            : '';
        return 'TextField(\n'
            '$indent  decoration: InputDecoration(\n'
            '$indent    hintText: \'$hintText\',\n'
            '$indent    border: OutlineInputBorder(\n'
            '$indent      $radius'
            '$indent    ),\n'
            '$indent  ),\n'
            '$indent)';

      case ComponentType.text:
      case ComponentType.heading:
        final text = node.textContent ?? 'Text';
        final isHeading = node.type == ComponentType.heading;
        final fontStyle = isHeading
            ? 'style: Theme.of(context).textTheme.headlineMedium'
            : styles.fontSize != null || styles.textColor != null
            ? 'style: TextStyle(\n'
                  '${styles.fontSize != null ? '$indent    fontSize: ${styles.fontSize},\n' : ''}'
                  '${styles.textColor != null ? '$indent    color: ${_parseColorHex(styles.textColor!)},\n' : ''}'
                  '$indent  )'
            : '';
        return 'Text(\n'
            '$indent  \'$text\',\n'
            '$indent  $fontStyle\n'
            '$indent)';

      case ComponentType.image:
        final widthAttr = styles.width != null
            ? 'width: ${styles.width},\n'
            : '';
        final heightAttr = styles.height != null
            ? 'height: ${styles.height},\n'
            : '';
        return 'Image.network(\n'
            '$indent  \'https://placeholder.co/150\',\n'
            '$indent  $widthAttr'
            '$indent  $heightAttr'
            '$indent  errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image),\n'
            '$indent)';

      case ComponentType.navbar:
        return 'Container(\n'
            '$indent  height: 56.0,\n'
            '$indent  $colorCode'
            '$indent  $paddingCode'
            '$indent  $decorationCode'
            '$indent  $childrenCode'
            '$indent)';

      case ComponentType.card:
        return 'Card(\n'
            '$indent  shape: RoundedRectangleBorder(\n'
            '$indent    borderRadius: BorderRadius.circular(${styles.borderRadius ?? 8.0}),\n'
            '$indent  ),\n'
            '$indent  child: Padding(\n'
            '$indent    padding: const EdgeInsets.all(${styles.padding ?? 16.0}),\n'
            '$indent    $childrenCode'
            '$indent  ),\n'
            '$indent)';

      case ComponentType.list:
        return 'ListView(\n'
            '$indent  shrinkWrap: true,\n'
            '$indent  physics: const NeverScrollableScrollPhysics(),\n'
            '$indent  children: [\n'
            '$indent    $childrenCode'
            '$indent  ],\n'
            '$indent)';

      case ComponentType.form:
      case ComponentType.container:
        // Basic Container wrapper
        final widthAttr = styles.width != null
            ? 'width: ${styles.width},\n'
            : '';
        final heightAttr = styles.height != null
            ? 'height: ${styles.height},\n'
            : '';

        if (widthAttr.isEmpty &&
            heightAttr.isEmpty &&
            colorCode.isEmpty &&
            decorationCode.isEmpty &&
            paddingCode.isEmpty &&
            marginCode.isEmpty) {
          // If container has no styling, just return layout child
          if (childrenCode.isNotEmpty) {
            return childrenCode
                .replaceFirst('child: ', '')
                .replaceFirst(',\n$indent)', '');
          }
        }

        return 'Container(\n'
            '$indent  $widthAttr'
            '$indent  $heightAttr'
            '$indent  $colorCode'
            '$indent  $paddingCode'
            '$indent  $marginCode'
            '$indent  $decorationCode'
            '$indent  $childrenCode'
            '$indent)';
    }
  }

  /// Maps CSS justify-content to MainAxisAlignment.
  static String _mapJustifyContent(String? value) {
    switch (value) {
      case 'center':
        return 'MainAxisAlignment.center';
      case 'flex-end':
      case 'end':
        return 'MainAxisAlignment.end';
      case 'space-between':
        return 'MainAxisAlignment.spaceBetween';
      case 'space-around':
        return 'MainAxisAlignment.spaceAround';
      case 'space-evenly':
        return 'MainAxisAlignment.spaceEvenly';
      case 'flex-start':
      case 'start':
      default:
        return 'MainAxisAlignment.start';
    }
  }

  /// Maps CSS align-items to CrossAxisAlignment.
  static String _mapAlignItems(String? value) {
    switch (value) {
      case 'center':
        return 'CrossAxisAlignment.center';
      case 'flex-end':
      case 'end':
        return 'CrossAxisAlignment.end';
      case 'stretch':
        return 'CrossAxisAlignment.stretch';
      case 'baseline':
        return 'CrossAxisAlignment.baseline';
      case 'flex-start':
      case 'start':
      default:
        return 'CrossAxisAlignment.start';
    }
  }

  /// Translates CSS colors to Flutter Color instantiations.
  static String _parseColorHex(String colorStr) {
    final trimmed = colorStr.trim();
    if (trimmed.startsWith('#')) {
      final hex = trimmed.replaceAll('#', '');
      if (hex.length == 6) {
        return 'const Color(0xFF${hex.toUpperCase()})';
      } else if (hex.length == 8) {
        return 'const Color(0x${hex.toUpperCase()})';
      }
    }

    // Named colors fallback
    switch (trimmed.toLowerCase()) {
      case 'red':
        return 'Colors.red';
      case 'blue':
        return 'Colors.blue';
      case 'green':
        return 'Colors.green';
      case 'yellow':
        return 'Colors.yellow';
      case 'black':
        return 'Colors.black';
      case 'white':
        return 'Colors.white';
      case 'grey':
      case 'gray':
        return 'Colors.grey';
      case 'transparent':
        return 'Colors.transparent';
      default:
        // Default color fallback
        return 'const Color(0xFF7C6AF7)'; // brand theme primary
    }
  }
}
