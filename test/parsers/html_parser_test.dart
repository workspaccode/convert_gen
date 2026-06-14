import 'package:flutter_test/flutter_test.dart';
import 'package:convert_gen/core/models/component_node.dart';
import 'package:convert_gen/core/parsers/html_parser.dart';

void main() {
  group('HTML Parser Tests', () {
    test('Should parse simple button element with inline styles', () {
      const html = '<button style="background-color: #7C6AF7; color: #ffffff; padding: 12px;">Click Me</button>';
      final nodes = HtmlParser.parse(html);

      expect(nodes.length, 1);
      final node = nodes.first;

      expect(node.type, ComponentType.button);
      expect(node.textContent, 'Click Me');
      expect(node.styles.backgroundColor, '#7C6AF7');
      expect(node.styles.textColor, '#ffffff');
      expect(node.styles.padding, 12.0);
    });

    test('Should classify inputs, headings, and paragraphs correctly', () {
      const html = '''
        <div>
          <h1>Welcome Home</h1>
          <input type="text" placeholder="Your Name" style="border-radius: 6px;"/>
          <p>Some paragraph text</p>
        </div>
      ''';
      
      final nodes = HtmlParser.parse(html);
      expect(nodes.length, 1);

      final root = nodes.first;
      expect(root.type, ComponentType.card); // div with children > 2 is classified as card!
      expect(root.children.length, 3);

      final heading = root.children[0];
      expect(heading.type, ComponentType.heading);
      expect(heading.textContent, 'Welcome Home');

      final input = root.children[1];
      expect(input.type, ComponentType.input);
      expect(input.styles.borderRadius, 6.0);

      final text = root.children[2];
      expect(text.type, ComponentType.text);
      expect(text.textContent, 'Some paragraph text');
    });

    test('Should parse flex-box rules correctly', () {
      const html = '<div style="display: flex; flex-direction: row; justify-content: center; align-items: stretch;"></div>';
      final nodes = HtmlParser.parse(html);
      
      expect(nodes.length, 1);
      final node = nodes.first;

      expect(node.styles.display, 'flex');
      expect(node.styles.flexDirection, 'row');
      expect(node.styles.justifyContent, 'center');
      expect(node.styles.alignItems, 'stretch');
    });
  });
}
