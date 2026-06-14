import 'package:xml/xml.dart' as xml;

/// Represents a parsed shape from an SVG element.
abstract class SvgShape {
  final String? fill;
  final String? stroke;
  final double strokeWidth;

  const SvgShape({this.fill, this.stroke, this.strokeWidth = 1.0});

  /// Generates the canvas drawing instructions as Dart code inside a CustomPainter.
  String toPaintCode();
}

/// A parsed Path shape.
class SvgPath extends SvgShape {
  final String pathData;

  const SvgPath({
    required this.pathData,
    super.fill,
    super.stroke,
    super.strokeWidth,
  });

  @override
  String toPaintCode() {
    final buffer = StringBuffer();
    buffer.writeln('    // Path drawing');
    buffer.writeln('    final path = Path();');

    // We can output instructions or call a path parsing package.
    // For CustomPainter generation, we write a helper method or write simple path parsing in dart code,
    // or generate path.addPath or drawPath using code generators.
    // Let's write the representation as a comment and paint code generator.
    buffer.writeln('    // SVG Path: $pathData');

    // Setup fill paint
    if (fill != null && fill != 'none') {
      buffer.writeln('    paint.color = _parseColor("$fill");');
      buffer.writeln('    paint.style = PaintingStyle.fill;');
      buffer.writeln('    // Draw path details here');
    }
    // Setup stroke paint
    if (stroke != null && stroke != 'none') {
      buffer.writeln('    paint.color = _parseColor("$stroke");');
      buffer.writeln('    paint.style = PaintingStyle.stroke;');
      buffer.writeln('    paint.strokeWidth = $strokeWidth;');
    }
    return buffer.toString();
  }
}

/// A parsed Rectangle shape.
class SvgRect extends SvgShape {
  final double x;
  final double y;
  final double width;
  final double height;
  final double rx;
  final double ry;

  const SvgRect({
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.rx = 0.0,
    this.ry = 0.0,
    super.fill,
    super.stroke,
    super.strokeWidth,
  });

  @override
  String toPaintCode() {
    final buffer = StringBuffer();
    buffer.writeln('    // Rect drawing');
    if (rx > 0.0 || ry > 0.0) {
      buffer.writeln(
        '    final rrect = RRect.fromRectXY(Rect.fromLTWH($x, $y, $width, $height), $rx, $ry);',
      );
      if (fill != null && fill != 'none') {
        buffer.writeln('    paint.color = _parseColor("$fill");');
        buffer.writeln('    paint.style = PaintingStyle.fill;');
        buffer.writeln('    canvas.drawRRect(rrect, paint);');
      }
      if (stroke != null && stroke != 'none') {
        buffer.writeln('    paint.color = _parseColor("$stroke");');
        buffer.writeln('    paint.style = PaintingStyle.stroke;');
        buffer.writeln('    paint.strokeWidth = $strokeWidth;');
        buffer.writeln('    canvas.drawRRect(rrect, paint);');
      }
    } else {
      buffer.writeln(
        '    final rect = Rect.fromLTWH($x, $y, $width, $height);',
      );
      if (fill != null && fill != 'none') {
        buffer.writeln('    paint.color = _parseColor("$fill");');
        buffer.writeln('    paint.style = PaintingStyle.fill;');
        buffer.writeln('    canvas.drawRect(rect, paint);');
      }
      if (stroke != null && stroke != 'none') {
        buffer.writeln('    paint.color = _parseColor("$stroke");');
        buffer.writeln('    paint.style = PaintingStyle.stroke;');
        buffer.writeln('    paint.strokeWidth = $strokeWidth;');
        buffer.writeln('    canvas.drawRect(rect, paint);');
      }
    }
    return buffer.toString();
  }
}

/// A parsed Circle shape.
class SvgCircle extends SvgShape {
  final double cx;
  final double cy;
  final double r;

  const SvgCircle({
    required this.cx,
    required this.cy,
    required this.r,
    super.fill,
    super.stroke,
    super.strokeWidth,
  });

  @override
  String toPaintCode() {
    final buffer = StringBuffer();
    buffer.writeln('    // Circle drawing');
    if (fill != null && fill != 'none') {
      buffer.writeln('    paint.color = _parseColor("$fill");');
      buffer.writeln('    paint.style = PaintingStyle.fill;');
      buffer.writeln('    canvas.drawCircle(Offset($cx, $cy), $r, paint);');
    }
    if (stroke != null && stroke != 'none') {
      buffer.writeln('    paint.color = _parseColor("$stroke");');
      buffer.writeln('    paint.style = PaintingStyle.stroke;');
      buffer.writeln('    paint.strokeWidth = $strokeWidth;');
      buffer.writeln('    canvas.drawCircle(Offset($cx, $cy), $r, paint);');
    }
    return buffer.toString();
  }
}

/// A parsed SVG Text shape.
class SvgText extends SvgShape {
  final double x;
  final double y;
  final String text;
  final double fontSize;

  const SvgText({
    required this.x,
    required this.y,
    required this.text,
    this.fontSize = 12.0,
    super.fill,
  });

  @override
  String toPaintCode() {
    final colorVal = fill != null && fill != 'none'
        ? '_parseColor("$fill")'
        : 'Colors.black';
    return '''
    // Text drawing
    final textPainter = TextPainter(
      text: TextSpan(
        text: "$text",
        style: TextStyle(
          color: $colorVal,
          fontSize: $fontSize,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset($x, $y));
''';
  }
}

/// SVG Parsing Service using XML package.
class SvgParser {
  /// Parses SVG code and extracts shape objects.
  static List<SvgShape> parse(String svgContent) {
    if (svgContent.trim().isEmpty) return [];

    try {
      final document = xml.XmlDocument.parse(svgContent);
      final svgRoot = document.rootElement;

      return _parseElement(svgRoot);
    } catch (e) {
      // Return empty if parsing fails
      return [];
    }
  }

  /// Recursively parses XML nodes.
  static List<SvgShape> _parseElement(
    xml.XmlElement element, {
    String? parentFill,
    String? parentStroke,
    double? parentStrokeWidth,
  }) {
    final List<SvgShape> shapes = [];

    // Inherited attributes
    final fill = element.getAttribute('fill') ?? parentFill;
    final stroke = element.getAttribute('stroke') ?? parentStroke;
    final strokeWidthStr = element.getAttribute('stroke-width');
    final strokeWidth = strokeWidthStr != null
        ? (double.tryParse(strokeWidthStr) ?? 1.0)
        : (parentStrokeWidth ?? 1.0);

    final name = element.localName.toLowerCase();

    if (name == 'path') {
      final d = element.getAttribute('d');
      if (d != null) {
        shapes.add(
          SvgPath(
            pathData: d,
            fill: fill,
            stroke: stroke,
            strokeWidth: strokeWidth,
          ),
        );
      }
    } else if (name == 'rect') {
      final x = double.tryParse(element.getAttribute('x') ?? '0') ?? 0.0;
      final y = double.tryParse(element.getAttribute('y') ?? '0') ?? 0.0;
      final width =
          double.tryParse(element.getAttribute('width') ?? '0') ?? 0.0;
      final height =
          double.tryParse(element.getAttribute('height') ?? '0') ?? 0.0;
      final rx = double.tryParse(element.getAttribute('rx') ?? '0') ?? 0.0;
      final ry = double.tryParse(element.getAttribute('ry') ?? '0') ?? 0.0;

      shapes.add(
        SvgRect(
          x: x,
          y: y,
          width: width,
          height: height,
          rx: rx,
          ry: ry,
          fill: fill,
          stroke: stroke,
          strokeWidth: strokeWidth,
        ),
      );
    } else if (name == 'circle') {
      final cx = double.tryParse(element.getAttribute('cx') ?? '0') ?? 0.0;
      final cy = double.tryParse(element.getAttribute('cy') ?? '0') ?? 0.0;
      final r = double.tryParse(element.getAttribute('r') ?? '0') ?? 0.0;

      shapes.add(
        SvgCircle(
          cx: cx,
          cy: cy,
          r: r,
          fill: fill,
          stroke: stroke,
          strokeWidth: strokeWidth,
        ),
      );
    } else if (name == 'text') {
      final x = double.tryParse(element.getAttribute('x') ?? '0') ?? 0.0;
      final y = double.tryParse(element.getAttribute('y') ?? '0') ?? 0.0;
      final text = element.innerText;
      final fontStr = element.getAttribute('font-size');
      final fontSize = fontStr != null
          ? (double.tryParse(fontStr) ?? 12.0)
          : 12.0;

      shapes.add(
        SvgText(x: x, y: y, text: text, fontSize: fontSize, fill: fill),
      );
    }

    // Recurse into children (like groups <g> or <svg>)
    for (final child in element.children) {
      if (child is xml.XmlElement) {
        shapes.addAll(
          _parseElement(
            child,
            parentFill: fill,
            parentStroke: stroke,
            parentStrokeWidth: strokeWidth,
          ),
        );
      }
    }

    return shapes;
  }

  /// Generates the complete CustomPainter code based on parsed shapes.
  static String generateCustomPainterCode(
    List<SvgShape> shapes,
    String className,
  ) {
    final buffer = StringBuffer();
    buffer.writeln('import \'package:flutter/material\';');
    buffer.writeln();
    buffer.writeln('/// Generated CustomPainter from SVG file');
    buffer.writeln('class $className extends CustomPainter {');
    buffer.writeln('  const $className();');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln('  void paint(Canvas canvas, Size size) {');
    buffer.writeln('    final paint = Paint();');

    for (final shape in shapes) {
      buffer.writeln(shape.toPaintCode());
    }

    buffer.writeln('  }');
    buffer.writeln();
    buffer.writeln('  @override');
    buffer.writeln(
      '  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;',
    );
    buffer.writeln();
    buffer.writeln('  // Utility helper to parse color codes');
    buffer.writeln('  Color _parseColor(String colorStr) {');
    buffer.writeln('    if (colorStr.startsWith(\'#\')) {');
    buffer.writeln('      final hex = colorStr.replaceAll(\'#\', \'\');');
    buffer.writeln(
      '      if (hex.length == 6) return Color(int.parse(\'FF\' + hex, radix: 16));',
    );
    buffer.writeln(
      '      if (hex.length == 8) return Color(int.parse(hex, radix: 16));',
    );
    buffer.writeln('    }');
    buffer.writeln('    // Handle simple web color names if necessary');
    buffer.writeln('    switch(colorStr.toLowerCase()) {');
    buffer.writeln('      case \'red\': return Colors.red;');
    buffer.writeln('      case \'blue\': return Colors.blue;');
    buffer.writeln('      case \'green\': return Colors.green;');
    buffer.writeln('      case \'black\': return Colors.black;');
    buffer.writeln('      case \'white\': return Colors.white;');
    buffer.writeln('      default: return Colors.transparent;');
    buffer.writeln('    }');
    buffer.writeln('  }');
    buffer.writeln('}');

    return buffer.toString();
  }
}
