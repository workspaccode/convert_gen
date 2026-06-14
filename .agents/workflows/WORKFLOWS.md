---
description: 
---

# Brillance Desktop — Development Workflows

---

## Workflow 1: New Feature Development

### قبل ما تبدأ أي feature جديدة:
1. ابدأ بالـ Model أولاً (ComponentNode, DesignToken, etc.)
2. اكتب الـ Repository interface
3. اكتب الـ Cubit/Bloc مع كل الـ states
4. ابني الـ UI آخر حاجة

### Template جاهز لكل feature:
features/my_feature/
├── data/
│ ├── my_feature_repository.dart # implementation
│ └── my_feature_repository_impl.dart
├── domain/
│ ├── models/
│ │ └── my_feature_model.dart
│ └── failures/
│ └── my_feature_failure.dart
├── presentation/
│ ├── bloc/
│ │ ├── my_feature_cubit.dart
│ │ └── my_feature_state.dart
│ ├── screens/
│ │ └── my_feature_screen.dart
│ └── widgets/
│ └── my_feature_widget.dart
└── my_feature.dart # barrel export

text

---

## Workflow 2: HTML File Import Flow
User drops .html file on app
↓
FileService.readFile(path) → String (dart:io)
↓
HtmlParser.parse(htmlString) → List<ComponentNode>
├── BeautifulSoup-equivalent in Dart (html package)
├── Extract tag, id, classes, inline styles
├── Classify each node → ComponentType
└── Build ComponentNode tree
↓
ImportCubit.emit(ComponentsLoaded(components))
↓
GalleryScreen shows component grid
↓
User clicks component
↓
InspectorCubit.selectComponent(component)
↓
[Left: preview] [Right: generate code button]
↓
User presses Ctrl+Enter or "Generate"
↓
AiService.generate(component) → Isolate
├── Build prompt from ComponentNode
├── Run llama.cpp inference via FFI
└── Return Flutter code string
↓
CodePanelWidget shows result with syntax highlight
↓
User: [Copy] or [Save] or [Download .dart]

text

---

## Workflow 3: Local AI Setup Flow
App first launch
↓
AiService.initialize()
↓
Check {app_support}/models/qwen2.5-coder.gguf
↓
┌─────────────────────────────┐
│ File exists? │
│ │
│ YES → load model → ready ✅ │
│ │
│ NO → Show setup screen: │
│ "Download AI Model (~900MB)│
│ or Use Cloud AI (needs │
│ internet)" │
│ │
│ [Download Local Model] │
│ [Use Cloud Instead] │
└─────────────────────────────┘
↓ (Download chosen)
DownloadService.downloadModel(
url: 'https://huggingface.co/...',
destination: modelsPath,
onProgress: (p) => emit(Downloading(p))
)
↓
Model ready → AiService.loadModel() via FFI
↓
App fully functional offline ✅

text

---

## Workflow 4: Design System Generation Flow
User opens Design System Generator
↓
Step 1: Brand Input
- Brand name
- Primary color (ColorPicker widget)
- Style preset: minimal/saas/corporate/mobile/ai
↓
Step 2: Token Generation (local — no AI needed)
DesignSystemService.generate(primaryColor, preset)
├── ColorScale.generate(hex) → 10 shades (50-900)
├── TypographyScale.generate(preset) → TextTheme
├── SpacingScale.standard →

├── RadiusScale.generate(preset) → BorderRadius map
└── ShadowScale.generate(preset) → List<BoxShadow>
↓
Step 3: Live Preview
- Show all tokens in preview panel
- Light/Dark toggle
- RTL toggle
- Click any token to edit inline
↓
Step 4: Export
ExportService.exportDesignSystem(tokens, format)
├── format: dart → ThemeData file
├── format: css → CSS variables
├── format: json → Style Dictionary
└── format: zip → all formats bundled

text

---

## Workflow 5: Canvas → Flutter Code Flow
User opens 2D Canvas
↓
CanvasBloc initializes with empty scene
↓
User draws shapes using tools:
Rectangle → CanvasRect added to scene
Circle → CanvasCircle added to scene
Text → CanvasText added to scene
Container → CanvasContainer added to scene
↓
User selects element → PropertiesPanel shows:
- Fill color
- Border (color, width, radius)
- Shadow
- Typography (if text)
- Flex layout (row/column/stack)
↓
User clicks "Export as Flutter"
↓
CanvasToComponentConverter.convert(scene)
→ Builds ComponentNode tree from canvas objects
↓
AiService.generate(componentTree) → Isolate
↓
Flutter code shown in CodePanel
↓
[Copy] [Download .dart] [Save to Library]

text

---

## Workflow 6: Git Commit Workflow

### Branch naming:
feat/html-parser
feat/ai-service
fix/canvas-export
refactor/bloc-states
docs/readme-update

text

### Commit message format:
feat(parser): Add HTML inline style extractor
fix(ai): Handle model load failure gracefully
refactor(gallery): Extract ComponentCard widget
docs(workflow): Add canvas export workflow
test(parser): Add unit tests for type classifier

text

### قبل كل commit:
```bash
flutter analyze          # no errors allowed
flutter test             # all tests pass
dart format lib/         # format all files
```

---

## Workflow 7: Release Workflow

### Windows Release:
```bash
flutter build windows --release
# Output: build/windows/x64/runner/Release/

# NSIS installer
makensis installer.nsi
# Output: BrillanceSetup-1.0.0.exe
```

### macOS Release:
```bash
flutter build macos --release
# Output: build/macos/Build/Products/Release/Brillance.app

# Create DMG
create-dmg Brillance.app --out Brillance-1.0.0.dmg
```

### Version numbering (pubspec.yaml):
1.0.0 → Initial release
1.0.1 → Bug fixes
1.1.0 → New feature added
2.0.0 → Breaking change / Major redesign

text

---

## Workflow 8: Testing Strategy

### Unit Tests (REQUIRED for):
test/
├── parsers/
│ ├── html_parser_test.dart # type classification
│ ├── svg_parser_test.dart
│ └── figma_parser_test.dart
├── ai/
│ ├── prompt_builder_test.dart # prompt format
│ └── code_validator_test.dart # output validation
├── design_system/
│ ├── color_scale_test.dart
│ └── token_generator_test.dart
└── export/
├── dart_exporter_test.dart
└── zip_exporter_test.dart

text

### Widget Tests (for critical screens):
test/widgets/
├── gallery_screen_test.dart
├── code_panel_test.dart
└── design_system_preview_test.dart

text

### Run all tests:
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
```

---

## Workflow 9: AI Prompt Optimization

### لو الـ generated code مش صح:
1. افتح `lib/core/ai/prompt_builder.dart`
2. عدّل الـ system prompt
3. أضف examples (few-shot) للـ component type ده
4. اختبر بـ `flutter test test/ai/prompt_builder_test.dart`

### Few-shot example pattern:
```dart
String buildPromptWithExamples(ComponentNode component) {
  final example = _getExample(component.type);
  
  return '''
$_systemPrompt

Example input:
${example.input}

Example output:
${example.output}

Now convert this:
${component.toPromptString()}

Output:
''';
}
```

---

## Workflow 10: llama.cpp FFI Integration

### الملفات المطلوبة:
lib/core/ai/
├── llama_ffi.dart # FFI bindings
├── llama_ffi_bindings.dart # Generated bindings (ffigen)
├── ai_service.dart # High-level service
├── prompt_builder.dart # Prompt templates
└── model_manager.dart # Download + load model

text

### FFI Setup:
```dart
// llama_ffi.dart
import 'dart:ffi';
import 'dart:io';

class LlamaFFI {
  static late DynamicLibrary _lib;
  
  static void initialize() {
    if (Platform.isWindows) {
      _lib = DynamicLibrary.open('llama.dll');
    } else if (Platform.isMacOS) {
      _lib = DynamicLibrary.open('libllama.dylib');
    } else {
      _lib = DynamicLibrary.open('libllama.so');
    }
  }
  
  // Inference in separate isolate
  static Future<String> generate(String prompt) async {
    return await Isolate.run(() => _runInference(prompt));
  }
  
  static String _runInference(String prompt) {
    // llama.cpp C API calls via FFI
    // ...
    return generatedCode;
  }
}
```

### المكتبات المطلوبة في pubspec.yaml:
```yaml
dependencies:
  flutter_bloc: ^8.1.6
  equatable: ^2.0.5
  get_it: ^7.7.0
  hive_flutter: ^1.1.0
  dio: ^5.7.0
  html: ^0.15.4
  xml: ^6.5.0
  webview_flutter: ^4.10.0
  three_js: ^0.0.9
  flutter_highlight: ^0.7.0
  window_manager: ^0.3.9
  local_notifier: ^0.1.6
  file_picker: ^8.1.4
  path_provider: ^2.1.4
  encrypt: ^5.0.3
  ffi: ^2.1.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  bloc_test: ^9.1.7
  mocktail: ^1.0.4
  ffigen: ^14.0.1
```
