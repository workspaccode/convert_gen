import 'package:flutter_test/flutter_test.dart';
import 'package:convert_gen/core/models/component_node.dart';
import 'package:convert_gen/core/ai/prompt_builder.dart';

void main() {
  group('Prompt Builder Tests', () {
    test('Should format prompt containing component name, type, and rules', () {
      const component = ComponentNode(
        id: 'btn_1',
        name: 'submit_button',
        type: ComponentType.button,
        styles: ComponentStyles(
          backgroundColor: '#7C6AF7',
          padding: 12.0,
        ),
        textContent: 'Save Details',
      );

      final prompt = PromptBuilder.buildPrompt(component);

      // Verify essential specifications
      expect(prompt, contains('Component Type: button'));
      expect(prompt, contains('background-color: #7C6AF7;'));
      expect(prompt, contains('padding: 12.0px;'));
      expect(prompt, contains('Save Details'));
      
      // Verify strict rules are present
      expect(prompt, contains('Use Material 3 widgets only'));
      expect(prompt, contains('Support RTL with Directionality widget'));
      expect(prompt, contains('class SubmitButton extends StatelessWidget {'));
    });

    test('Should include few-shot examples inside optimized prompts', () {
      const component = ComponentNode(
        id: 'inp_1',
        name: 'search_field',
        type: ComponentType.input,
        styles: ComponentStyles(),
      );

      final prompt = PromptBuilder.buildPromptWithExamples(component);

      expect(prompt, contains('Example input:'));
      expect(prompt, contains('Example output:'));
      expect(prompt, contains('Now convert this:'));
      expect(prompt, contains('class SearchField extends StatelessWidget {'));
    });
  });
}
