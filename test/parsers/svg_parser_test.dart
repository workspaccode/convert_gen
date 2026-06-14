import 'package:flutter_test/flutter_test.dart';
import 'package:convert_gen/core/parsers/svg_parser.dart';

void main() {
  group('SVG Parser Tests', () {
    test('Should parse basic rectangle and circle from SVG', () {
      const svg = '''
        <svg height="100" width="100">
          <rect x="10" y="10" width="30" height="30" fill="#ff0000" />
          <circle cx="50" cy="50" r="20" fill="blue" stroke="#000000" stroke-width="2" />
        </svg>
      ''';

      final shapes = SvgParser.parse(svg);
      expect(shapes.length, 2);

      // Verify Rect
      final rect = shapes[0] as SvgRect;
      expect(rect.x, 10.0);
      expect(rect.y, 10.0);
      expect(rect.width, 30.0);
      expect(rect.height, 30.0);
      expect(rect.fill, '#ff0000');

      // Verify Circle
      final circle = shapes[1] as SvgCircle;
      expect(circle.cx, 50.0);
      expect(circle.cy, 50.0);
      expect(circle.r, 20.0);
      expect(circle.fill, 'blue');
      expect(circle.stroke, '#000000');
      expect(circle.strokeWidth, 2.0);
    });

    test('Should parse paths and inherited group tags', () {
      const svg = '''
        <svg>
          <g fill="green">
            <path d="M 10 10 L 20 20 Z" />
          </g>
        </svg>
      ''';

      final shapes = SvgParser.parse(svg);
      expect(shapes.length, 1);

      final path = shapes.first as SvgPath;
      expect(path.pathData, 'M 10 10 L 20 20 Z');
      expect(path.fill, 'green'); // Inherited from group parent <g>!
    });

    test('Should generate valid CustomPainter code', () {
      const svg = '<svg><circle cx="10" cy="10" r="5" fill="#FF00FF" /></svg>';
      final shapes = SvgParser.parse(svg);
      
      final code = SvgParser.generateCustomPainterCode(shapes, 'MyTestPainter');
      expect(code, contains('class MyTestPainter extends CustomPainter'));
      expect(code, contains('canvas.drawCircle(Offset(10.0, 10.0), 5.0, paint)'));
    });
  });
}
