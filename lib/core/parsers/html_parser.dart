import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' show parseFragment;
import '../models/component_node.dart';

/// Service to parse HTML strings and map them to ComponentNode trees.
class HtmlParser {
  /// Parses an HTML string and returns a list of root ComponentNodes.
  static List<ComponentNode> parse(String htmlContent) {
    if (htmlContent.trim().isEmpty) return [];

    final fragment = parseFragment(htmlContent);
    final List<ComponentNode> nodes = [];

    int index = 0;
    for (final child in fragment.children) {
      final node = _parseElement(child, 'node_${index++}');
      if (node != null) {
        nodes.add(node);
      }
    }
    return nodes;
  }

  /// Recursively parses a DOM element into a ComponentNode.
  static ComponentNode? _parseElement(dom.Element element, String idPath) {
    // We skip script, style, and metadata tags
    final ignoredTags = {'script', 'style', 'head', 'meta', 'link', 'title'};
    if (ignoredTags.contains(element.localName?.toLowerCase())) {
      return null;
    }

    final tag = element.localName?.toLowerCase() ?? 'div';
    final id = element.id.isNotEmpty ? element.id : idPath;
    final name = element.className.isNotEmpty
        ? '${tag}_${element.className.split(' ').first}'
        : tag;

    final styles = _parseInlineStyles(element.attributes['style'] ?? '');

    // Process children
    final List<ComponentNode> childrenNodes = [];
    int childIndex = 0;
    for (final child in element.children) {
      final childNode = _parseElement(child, '${idPath}_$childIndex');
      if (childNode != null) {
        childrenNodes.add(childNode);
        childIndex++;
      }
    }

    // Classify type based on rules
    final type = _classifyType(element, childrenNodes.length);

    // Get text content (only if there are no element children or it's a leaf node)
    String? textContent;
    if (childrenNodes.isEmpty && element.text.trim().isNotEmpty) {
      textContent = element.text.trim();
    } else if (childrenNodes.isNotEmpty &&
        element.nodes.any((n) => n is dom.Text && n.text.trim().isNotEmpty)) {
      // Inline text mixed with tags - extract direct text children
      final directText = element.nodes
          .whereType<dom.Text>()
          .map((n) => n.text.trim())
          .where((s) => s.isNotEmpty)
          .join(' ');
      if (directText.isNotEmpty) {
        textContent = directText;
      }
    }

    return ComponentNode(
      id: id,
      name: name,
      type: type,
      styles: styles,
      children: childrenNodes,
      textContent: textContent,
    );
  }

  /// Classifies an element to a ComponentType according to the rules:
  /// - button/a → ComponentType.button
  /// - input/textarea → ComponentType.input
  /// - nav/header → ComponentType.navbar
  /// - img → ComponentType.image
  /// - h1-h6 → ComponentType.heading
  /// - p/span → ComponentType.text
  /// - form → ComponentType.form
  /// - ul/ol → ComponentType.list
  /// - div with children > 2 → ComponentType.card
  /// - section/main → ComponentType.container
  static ComponentType _classifyType(dom.Element element, int childCount) {
    final tag = element.localName?.toLowerCase() ?? 'div';

    if (tag == 'button' || tag == 'a') {
      return ComponentType.button;
    }
    if (tag == 'input' || tag == 'textarea' || tag == 'select') {
      return ComponentType.input;
    }
    if (tag == 'nav' || tag == 'header') {
      return ComponentType.navbar;
    }
    if (tag == 'img') {
      return ComponentType.image;
    }
    if (RegExp(r'^h[1-6]$').hasMatch(tag)) {
      return ComponentType.heading;
    }
    if (tag == 'p' ||
        tag == 'span' ||
        tag == 'b' ||
        tag == 'i' ||
        tag == 'small') {
      return ComponentType.text;
    }
    if (tag == 'form') {
      return ComponentType.form;
    }
    if (tag == 'ul' || tag == 'ol') {
      return ComponentType.list;
    }
    if (tag == 'section' || tag == 'main' || tag == 'body') {
      return ComponentType.container;
    }
    if (tag == 'div') {
      if (childCount > 2) {
        return ComponentType.card;
      }
      return ComponentType.container;
    }

    // Fallback default
    return ComponentType.container;
  }

  /// Parses style strings and creates a ComponentStyles object.
  static ComponentStyles _parseInlineStyles(String styleString) {
    if (styleString.trim().isEmpty) return const ComponentStyles();

    String? backgroundColor;
    String? textColor;
    double? fontSize;
    String? fontWeight;
    double? padding;
    double? margin;
    double? width;
    double? height;
    double? borderRadius;
    String? borderColor;
    double? borderWidth;
    String? display;
    String? flexDirection;
    String? justifyContent;
    String? alignItems;

    // Split declarations
    final declarations = styleString.split(';');
    for (final decl in declarations) {
      if (decl.trim().isEmpty) continue;
      final parts = decl.split(':');
      if (parts.length < 2) continue;

      final key = parts[0].trim().toLowerCase();
      final val = parts.sublist(1).join(':').trim();

      switch (key) {
        case 'background-color':
        case 'background':
          backgroundColor = val;
          break;
        case 'color':
          textColor = val;
          break;
        case 'font-size':
          fontSize = _parsePixelValue(val);
          break;
        case 'font-weight':
          fontWeight = val;
          break;
        case 'padding':
          padding = _parsePixelValue(val);
          break;
        case 'margin':
          margin = _parsePixelValue(val);
          break;
        case 'width':
          width = _parsePixelValue(val);
          break;
        case 'height':
          height = _parsePixelValue(val);
          break;
        case 'border-radius':
          borderRadius = _parsePixelValue(val);
          break;
        case 'border-color':
          borderColor = val;
          break;
        case 'border-width':
          borderWidth = _parsePixelValue(val);
          break;
        case 'display':
          display = val;
          break;
        case 'flex-direction':
          flexDirection = val;
          break;
        case 'justify-content':
          justifyContent = val;
          break;
        case 'align-items':
          alignItems = val;
          break;
      }
    }

    return ComponentStyles(
      backgroundColor: backgroundColor,
      textColor: textColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      padding: padding,
      margin: margin,
      width: width,
      height: height,
      borderRadius: borderRadius,
      borderColor: borderColor,
      borderWidth: borderWidth,
      display: display,
      flexDirection: flexDirection,
      justifyContent: justifyContent,
      alignItems: alignItems,
    );
  }

  /// Helper to extract numeric values from pixel attributes (e.g., '16px' -> 16.0).
  static double? _parsePixelValue(String value) {
    final clean = value.replaceAll(RegExp(r'[a-zA-Z%]'), '').trim();
    return double.tryParse(clean);
  }
}
