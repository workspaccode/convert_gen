---
trigger: glob
---

# Brillance Desktop — AI Agent Rules

## Project Identity
- Name: Brillance Desktop
- Type: Flutter Desktop Application (Windows / macOS / Linux)
- Purpose: Convert HTML/Figma/SVG files to Flutter widget code using local AI
- Primary Language: Dart / Flutter
- AI Model: Local GGUF model via dart:ffi (no Ollama, no external process)

---

## Tech Stack (STRICT — do not suggest alternatives)
- Framework:     Flutter (stable channel)
- Language:      Dart 3.x
- State Mgmt:    flutter_bloc (Bloc + Cubit pattern only)
- Local DB:      Hive or Isar (no SQLite unless asked)
- File Access:   dart:io (direct filesystem)
- HTML Parsing:  html (pub.dev dart package)
- SVG Parsing:   xml (pub.dev dart package)
- HTTP:          dio
- AI (local):    llama.cpp via dart:ffi (GGUF model directly)
- HTML Preview:  webview_flutter (desktop)
- 3D Rendering:  three_js (pub.dev)
- Code Highlight: flutter_highlight
- Notifications: local_notifier
- Window:        window_manager
- Installer:     NSIS (Windows) / DMG (macOS)

---

## Architecture Rules

### Folder Structure (MANDATORY)
lib/
├── core/
│   ├── ai/              # Local AI model integration (llama.cpp FFI)
│   ├── parsers/         # HTML, SVG, Figma parsers
│   ├── models/          # Data models (ComponentNode, DesignToken, etc.)
│   ├── services/        # FileService, ExportService, CacheService
│   ├── utils/           # Helpers, extensions, constants
│   └── widgets/         # Shared reusable widgets
├── features/
│   ├── import/          # File import screen + drag & drop
│   ├── gallery/         # Component gallery + preview
│   ├── inspector/       # Element inspector + code panel
│   ├── canvas/          # 2D canvas editor
│   ├── canvas_3d/       # 3D canvas editor (three_js)
│   ├── design_system/   # Design system generator
│   ├── settings/        # App settings + AI model management
│   └── export/          # Export manager (dart/css/zip)
├── app/
│   ├── app.dart         # MaterialApp root
│   ├── router.dart      # GoRouter configuration
│   └── theme.dart       # AppTheme (dark first)
└── main.dart

### State Management Rules
- Every feature has its own Bloc/Cubit
- NO setState() outside of simple animations
- NO Provider — use Bloc only
- Events are named: VerbNounEvent (e.g. LoadComponentsEvent)
- States are named: NounStatus (e.g. ComponentsLoaded, ComponentsError)

### Model Rules
- All models are immutable (use copyWith)
- All models implement toJson() / fromJson()
- All models override == and hashCode (use equatable)

```dart
// CORRECT model pattern
class ComponentNode extends Equatable {
  final String id;
  final String name;
  final ComponentType type;
  final ComponentStyles styles;
  final List<ComponentNode> children;

  const ComponentNode({
    required this.id,
    required this.name,
    required this.type,
    required this.styles,
    this.children = const [],
  });

  ComponentNode copyWith({...}) => ComponentNode(...);
  
  @override
  List<Object?> get props => [id, name, type, styles, children];
}
```

---

## AI Integration Rules (Local llama.cpp via FFI)

### Model Specs
- Format:    GGUF (quantized)
- Model:     Qwen2.5-Coder-1.5B-Instruct-Q4_K_M.gguf
- Size:      ~900MB
- Location:  {app_support_dir}/models/qwen2.5-coder.gguf
- Context:   4096 tokens max

### FFI Bridge Rules
- AI runs in a separate Isolate (NEVER on main thread)
- Use compute() or Isolate.spawn() for inference
- Timeout: 30 seconds max per generation
- If model not found → show download dialog
- If inference fails → fallback to rule-based compiler

### Prompt Engineering Rules
- Keep prompts under 800 tokens
- Strip HTML before sending (remove style attrs, empty tags)
- Always include component type in prompt
- Always specify: Material 3, StatelessWidget, RTL support

```dart
// CORRECT prompt format
String buildPrompt(ComponentNode component) => '''
Convert this UI component to a Flutter StatelessWidget.

Component Type: ${component.type.name}
Styles: ${component.styles.toPromptString()}
Children count: ${component.children.length}

Rules:
- Use Material 3 widgets only
- Use Theme.of(context) — never hardcode colors
- Add const constructors where possible
- Support RTL with Directionality widget
- Return ONLY Dart code, no explanation

class ${component.name.toPascalCase()} extends StatelessWidget {
''';
```

---

## Parser Rules

### HTML Parser
- Use the `html` dart package (NOT a backend call)
- Extract: tag, id, classes, styles, children, text
- Flatten inline styles to ComponentStyles
- Classify type by heuristic:
  - button/a → ComponentType.button
  - input/textarea → ComponentType.input
  - nav/header → ComponentType.navbar
  - img → ComponentType.image
  - h1-h6 → ComponentType.heading
  - p/span → ComponentType.text
  - form → ComponentType.form
  - ul/ol → ComponentType.list
  - div with children > 2 → ComponentType.card
  - section/main → ComponentType.container

### SVG Parser
- Use the `xml` dart package
- Parse: rect, circle, path, text, g (group)
- Convert to CustomPaint Flutter widget
- Extract fill colors as hex strings

### Figma Parser
- Use Figma REST API: api.figma.com/v1/files/{key}
- Requires internet connection (show indicator)
- Token stored in EncryptedSharedPreferences
- NEVER log or display the access token

---

## UI/UX Rules

### Theme (STRICT)
```dart
// Dark theme ONLY as primary
static const bgColor      = Color(0xFF0A0A0F);
static const surfaceColor = Color(0xFF111118);
static const surface2     = Color(0xFF1A1A24);
static const borderColor  = Color(0xFF2A2A3A);
static const accentColor  = Color(0xFF7C6AF7);
static const accent2      = Color(0xFFA78BFA);
static const textColor    = Color(0xFFF0F0FF);
static const mutedColor   = Color(0xFF8888AA);
static const successColor = Color(0xFF4ADE80);
static const errorColor   = Color(0xFFF87171);
```

### Layout Rules
- Min window size: 1280 × 720
- Default window size: 1440 × 900
- 3-panel layout (resizable):
  - Left panel:  280px (file tree / component list)
  - Center panel: flexible (preview / canvas)
  - Right panel: 360px (properties / code)
- All panels resizable with drag handle
- Keyboard shortcuts MUST be implemented

### Keyboard Shortcuts (MANDATORY)
### Layout Rules
- Min window size: 1280 × 720
- Default window size: 1440 × 900
- 3-panel layout (resizable):
  - Left panel:  280px (file tree / component list)
  - Center panel: flexible (preview / canvas)
  - Right panel: 360px (properties / code)
- All panels resizable with drag handle
- Keyboard shortcuts MUST be implemented

### Keyboard Shortcuts (MANDATORY)
Ctrl+O → Open file
Ctrl+K → Command palette
Ctrl+Z → Undo
Ctrl+Y → Redo
Ctrl+C → Copy selected code
Ctrl+D → Duplicate canvas element
Ctrl+/ → Toggle code panel
Ctrl+Enter → Generate Flutter code
Escape → Deselect / close modal
F11 → Toggle fullscreen

text

### Widget Rules
- Use const constructors everywhere possible
- Extract magic numbers to constants
- Every screen is a separate feature widget
- Loading states: CircularProgressIndicator.adaptive()
- Error states: show retry button always
- Empty states: show actionable empty state widget

---

## Code Quality Rules

### Naming
- Files:     snake_case.dart
- Classes:   PascalCase
- Variables: camelCase
- Constants: kCamelCase
- Enums:     PascalCase with camelCase values

### Documentation
- Every public class needs /// doc comment
- Every Bloc event/state needs /// doc comment
- Complex algorithms need inline comments

### Forbidden Patterns
- ❌ setState() for business logic
- ❌ Hardcoded colors (use AppTheme.*)
- ❌ Hardcoded strings (use AppStrings.*)
- ❌ Direct API calls in widgets
- ❌ print() — use AppLogger.log()
- ❌ dynamic type unless absolutely necessary
- ❌ late keyword without clear initialization

### Required Patterns
- ✅ Repository pattern for all data access
- ✅ Dependency injection via get_it
- ✅ Error handling with Either<Failure, Success>
- ✅ Loading/Error/Success states in every Cubit
- ✅ Unit tests for all parsers and AI service

---

## Export Rules

### Generated Flutter Code Standards
- Always StatelessWidget (StatefulWidget only if animation)
- Always const constructor
- Always /// doc comment on class
- Colors from Theme.of(context).colorScheme
- Text from Theme.of(context).textTheme
- Spacing: use multiples of 4 (4, 8, 12, 16, 24, 32)
- Border radius: use BorderRadius.circular() not direct radius

### Export Formats
- Single widget:    .dart file
- Full page:        .dart file (Screen + Widgets)
- Design system:    ThemeData .dart file
- ZIP bundle:       all widgets + index.dart + pubspec snippets

---

## Performance Rules
- AI inference: always in Isolate
- File parsing: always in compute()
- Large HTML: chunk into sections < 500 nodes each
- Image assets: cache with CachedNetworkImage
- List rendering: use ListView.builder (never .children for large lists)
- Canvas: use RepaintBoundary on complex painted areas
