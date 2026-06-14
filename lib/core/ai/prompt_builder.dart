import 'package:convert_gen/core/models/component_node.dart';
import 'package:convert_gen/core/utils/string_extensions.dart';

/// Service to format ComponentNodes into highly optimized system/user prompts for local AI.
class PromptBuilder {
  /// Builds the prompt for a single ComponentNode.
  static String buildPrompt(ComponentNode component) {
    final styleStr = component.styles.toPromptString();
    final typeName = component.type.name;
    final className = component.name.toPascalCase();

    final prompt = StringBuffer();
    prompt.writeln('Convert this UI component to a Flutter StatelessWidget.');
    prompt.writeln();
    prompt.writeln('Component Type: $typeName');
    if (styleStr.isNotEmpty) {
      prompt.writeln('Styles: $styleStr');
    }
    if (component.textContent != null && component.textContent!.isNotEmpty) {
      prompt.writeln('Content text: "${component.textContent}"');
    }
    prompt.writeln('Children count: ${component.children.length}');

    // List children types if present
    if (component.children.isNotEmpty) {
      final childrenTypes = component.children
          .map((c) => c.type.name)
          .join(', ');
      prompt.writeln('Children types: [$childrenTypes]');
    }

    prompt.writeln();
    prompt.writeln('Rules:');
    prompt.writeln(
      '- Use Material 3 widgets only (e.g., FilledButton, OutlinedButton, TextField, Card).',
    );
    prompt.writeln(
      '- Use Theme.of(context) for styling parameters (colorScheme, textTheme) — never hardcode colors.',
    );
    prompt.writeln('- Add const constructors where possible.');
    prompt.writeln('- Support RTL with Directionality widget.');
    prompt.writeln(
      '- Return ONLY valid Dart code starting with class definition. Do NOT wrap in markdown code blocks. No explanations.',
    );
    prompt.writeln();
    prompt.writeln('class $className extends StatelessWidget {');

    return prompt.toString();
  }

  /// Builds a few-shot prompt for a component to improve quality, as shown in Workflow 9.
  static String buildPromptWithExamples(ComponentNode component) {
    final example = _getFewShotExample(component.type);

    final prompt = StringBuffer();
    prompt.writeln(
      'You are a senior Flutter expert. Convert components to beautiful Flutter code.',
    );
    prompt.writeln();
    prompt.writeln('Example input:');
    prompt.writeln(example.input);
    prompt.writeln();
    prompt.writeln('Example output:');
    prompt.writeln(example.output);
    prompt.writeln();
    prompt.writeln('Now convert this:');
    prompt.writeln(buildPrompt(component));
    prompt.writeln('Output:');

    return prompt.toString();
  }

  static _FewShotExample _getFewShotExample(ComponentType type) {
    switch (type) {
      case ComponentType.button:
        return const _FewShotExample(
          input:
              'Component Type: button\nStyles: background-color: #7C6AF7; color: #ffffff;\nContent text: "Get Started"',
          output: '''
class GetStartedButton extends StatelessWidget {
  const GetStartedButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: FilledButton(
        onPressed: () {},
        style: FilledButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Theme.of(context).colorScheme.onPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: const Text('Get Started'),
      ),
    );
  }
}''',
        );
      case ComponentType.input:
        return const _FewShotExample(
          input:
              'Component Type: input\nStyles: border-radius: 8px; border-color: #2A2A3A;\nContent text: "Enter Email"',
          output: '''
class EmailInputField extends StatelessWidget {
  const EmailInputField({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Enter Email',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );
  }
}''',
        );
      default:
        return const _FewShotExample(
          input:
              'Component Type: container\nStyles: background-color: #111118; padding: 16px;',
          output: '''
class CustomContainer extends StatelessWidget {
  const CustomContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const SizedBox.shrink(),
      ),
    );
  }
}''',
        );
    }
  }
}

class _FewShotExample {
  final String input;
  final String output;

  const _FewShotExample({required this.input, required this.output});
}
