import 'package:dio/dio.dart';
import '../models/component_node.dart';

/// Service to interact with the Figma API and parse Figma document nodes.
class FigmaParser {
  final Dio _dio;

  FigmaParser({Dio? dio}) : _dio = dio ?? Dio();

  /// Fetches a Figma file and converts a specific frame or the main document to ComponentNodes.
  /// The [personalAccessToken] is used in the headers and is never logged.
  Future<List<ComponentNode>> parseFigmaFile({
    required String fileKey,
    required String personalAccessToken,
    String? nodeId,
  }) async {
    try {
      final response = await _dio.get(
        'https://api.figma.com/v1/files/$fileKey',
        queryParameters: nodeId != null ? {'ids': nodeId} : null,
        options: Options(headers: {'X-Figma-Token': personalAccessToken}),
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;

        // If a specific nodeId was requested, Figma puts it in a document-like map
        if (nodeId != null) {
          final nodesMap = data['nodes'] as Map<String, dynamic>?;
          if (nodesMap != null && nodesMap.containsKey(nodeId)) {
            final nodeData =
                nodesMap[nodeId]['document'] as Map<String, dynamic>?;
            if (nodeData != null) {
              final rootNode = _parseFigmaNode(nodeData);
              return rootNode != null ? [rootNode] : [];
            }
          }
          return [];
        }

        // Parse whole document starting from the first canvas/frame
        final document = data['document'] as Map<String, dynamic>?;
        if (document != null) {
          final List<ComponentNode> components = [];
          final children = document['children'] as List<dynamic>?;
          if (children != null) {
            for (final canvas in children) {
              final canvasChildren = canvas['children'] as List<dynamic>?;
              if (canvasChildren != null) {
                for (final child in canvasChildren) {
                  final node = _parseFigmaNode(child as Map<String, dynamic>);
                  if (node != null) {
                    components.add(node);
                  }
                }
              }
            }
          }
          return components;
        }
      }
      return [];
    } catch (e) {
      // Avoid printing access tokens or detailed request headers in logs
      throw Exception('Figma API request failed: ${e.toString()}');
    }
  }

  /// Parses a single Figma node JSON and maps it recursively to a ComponentNode.
  ComponentNode? _parseFigmaNode(Map<String, dynamic> nodeJson) {
    final typeStr = nodeJson['type'] as String? ?? '';
    final id = nodeJson['id'] as String? ?? 'figma_node';
    final name = nodeJson['name'] as String? ?? 'element';

    // Map figma type to ComponentType
    ComponentType type = ComponentType.container;
    if (typeStr == 'TEXT') {
      type = ComponentType.text;
    } else if (typeStr == 'RECTANGLE' ||
        typeStr == 'ELLIPSE' ||
        typeStr == 'VECTOR') {
      type = ComponentType.image;
    } else if (typeStr == 'FRAME' ||
        typeStr == 'GROUP' ||
        typeStr == 'INSTANCE' ||
        typeStr == 'COMPONENT') {
      // Frames can be cards, lists, navbars, or standard containers depending on size/layout
      final children = nodeJson['children'] as List<dynamic>?;
      if (children != null && children.length > 2) {
        type = ComponentType.card;
      }
    }

    // Extract layout styles and fill colors
    final styles = _extractFigmaStyles(nodeJson);

    // Recursively parse children
    final List<ComponentNode> childNodes = [];
    final children = nodeJson['children'] as List<dynamic>?;
    if (children != null) {
      for (final child in children) {
        final parsedChild = _parseFigmaNode(child as Map<String, dynamic>);
        if (parsedChild != null) {
          childNodes.add(parsedChild);
        }
      }
    }

    final textContent = typeStr == 'TEXT'
        ? (nodeJson['characters'] as String?)
        : null;

    return ComponentNode(
      id: id,
      name: name,
      type: type,
      styles: styles,
      children: childNodes,
      textContent: textContent,
    );
  }

  /// Extracts styles (padding, margin, width, height, colors) from a Figma node JSON.
  ComponentStyles _extractFigmaStyles(Map<String, dynamic> nodeJson) {
    String? backgroundColor;
    String? textColor;
    double? fontSize;
    String? fontWeight;
    double? padding;
    double? width;
    double? height;
    double? borderRadius;
    String? display;
    String? flexDirection;
    String? justifyContent;
    String? alignItems;

    // Fills (Colors)
    final fills = nodeJson['fills'] as List<dynamic>?;
    if (fills != null && fills.isNotEmpty) {
      final solidFill = fills.firstWhere(
        (f) => f['type'] == 'SOLID' && f['visible'] != false,
        orElse: () => null,
      );
      if (solidFill != null) {
        final color = solidFill['color'] as Map<String, dynamic>?;
        if (color != null) {
          final r = ((color['r'] as num? ?? 0) * 255).round();
          final g = ((color['g'] as num? ?? 0) * 255).round();
          final b = ((color['b'] as num? ?? 0) * 255).round();
          final hex = '#${_toHex(r)}${_toHex(g)}${_toHex(b)}';

          if (nodeJson['type'] == 'TEXT') {
            textColor = hex;
          } else {
            backgroundColor = hex;
          }
        }
      }
    }

    // Border Radius
    if (nodeJson.containsKey('cornerRadius')) {
      borderRadius = (nodeJson['cornerRadius'] as num?)?.toDouble();
    }

    // Size
    final absoluteBoundingBox =
        nodeJson['absoluteBoundingBox'] as Map<String, dynamic>?;
    if (absoluteBoundingBox != null) {
      width = (absoluteBoundingBox['width'] as num?)?.toDouble();
      height = (absoluteBoundingBox['height'] as num?)?.toDouble();
    }

    // Layout (Auto Layout mapping)
    if (nodeJson['layoutMode'] == 'HORIZONTAL' ||
        nodeJson['layoutMode'] == 'VERTICAL') {
      display = 'flex';
      flexDirection = nodeJson['layoutMode'] == 'HORIZONTAL' ? 'row' : 'column';

      // Alignment
      final primaryAlign =
          nodeJson['primaryAxisAlignItems'] as String? ?? 'MIN';
      final counterAlign =
          nodeJson['counterAxisAlignItems'] as String? ?? 'MIN';

      justifyContent = _mapAlign(primaryAlign);
      alignItems = _mapAlign(counterAlign);

      // Padding
      final paddingLeft = (nodeJson['paddingLeft'] as num? ?? 0.0).toDouble();
      final paddingRight = (nodeJson['paddingRight'] as num? ?? 0.0).toDouble();
      final paddingTop = (nodeJson['paddingTop'] as num? ?? 0.0).toDouble();
      final paddingBottom = (nodeJson['paddingBottom'] as num? ?? 0.0)
          .toDouble();
      // Simplify to single padding value for model representations
      padding = (paddingLeft + paddingRight + paddingTop + paddingBottom) / 4.0;
    }

    // Typography
    final style = nodeJson['style'] as Map<String, dynamic>?;
    if (style != null) {
      fontSize = (style['fontSize'] as num?)?.toDouble();
      final weightNum = style['fontWeight'] as num?;
      if (weightNum != null) {
        fontWeight = weightNum.toString();
      }
    }

    return ComponentStyles(
      backgroundColor: backgroundColor,
      textColor: textColor,
      fontSize: fontSize,
      fontWeight: fontWeight,
      padding: padding,
      width: width,
      height: height,
      borderRadius: borderRadius,
      display: display,
      flexDirection: flexDirection,
      justifyContent: justifyContent,
      alignItems: alignItems,
    );
  }

  String _toHex(int val) {
    return val.toRadixString(16).padLeft(2, '0').toUpperCase();
  }

  String _mapAlign(String figmaAlign) {
    switch (figmaAlign) {
      case 'CENTER':
        return 'center';
      case 'MAX':
        return 'flex-end';
      case 'SPACE_BETWEEN':
        return 'space-between';
      case 'MIN':
      default:
        return 'flex-start';
    }
  }
}
