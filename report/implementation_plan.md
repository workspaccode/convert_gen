# Implementation Plan - Brillance Desktop

Brillance Desktop is a Flutter desktop application designed to convert HTML, Figma, and SVG files to premium, responsive Flutter widget code using a local AI model (Qwen2.5-Coder-1.5B-Instruct) via `dart:ffi`. This plan details the phased approach to building the application from a clean project base to a fully functional desktop experience.

## User Review Required

> [!IMPORTANT]
> **Dependencies and Local AI FFI Bindings**
> - The application uses `dart:ffi` to load `llama.dll`/`libllama.dylib`/`libllama.so` and run the model in a background Isolate.
> - A fallback compilation mechanism (rule-based compiler) will be implemented to generate basic Flutter widgets if the DLL is not present or fails to load.
> - We will use `flutter_bloc` for all state management, keeping layout responsive and implementing resizable panels.
> - A 3D Canvas feature using `three_js` is required; we will build a basic 3D preview/canvas.

## Proposed Changes

We will build the application in logical steps, beginning with the dependencies, then the data models, parsers, services, AI integration, and finally the presentation layer.

---

### Project Configuration & Setup

We will update dependencies in `pubspec.yaml` to include State Management, HTML/XML parsers, Database, FFI, Window Manager, and UI libraries.

#### [MODIFY] [pubspec.yaml](file:///d:/Idea-SAAS/convert_gen/pubspec.yaml)
Add dependencies:
- State Management: `flutter_bloc`, `equatable`
- Dependency Injection: `get_it`
- Local DB & Storage: `hive_flutter`, `path_provider`
- Network: `dio`
- Parsing: `html`, `xml`
- Desktop UI integration: `window_manager`, `local_notifier`, `file_picker`
- AI FFI: `ffi`
- Code Display & Canvas: `flutter_highlight`, `three_js`, `webview_flutter`, `encrypt`

---

### Core Domain Models

We need immutable, equatable data models for components, design tokens, and application state.

#### [NEW] [component_node.dart](file:///d:/Idea-SAAS/convert_gen/lib/core/models/component_node.dart)
Defines `ComponentNode` (representing tags/elements parsed from files or canvas), `ComponentType` (button, input, container, etc.), and `ComponentStyles` (color, margin, padding, border, alignment).

#### [NEW] [design_token.dart](file:///d:/Idea-SAAS/convert_gen/lib/core/models/design_token.dart)
Defines `DesignToken` and style presets (colors, typography scales, border radii, shadows).

---

### File Parsers (HTML, SVG, Figma)

Parsers must run efficiently (using `compute()` for larger files) and extract component structure.

#### [NEW] [html_parser.dart](file:///d:/Idea-SAAS/convert_gen/lib/core/parsers/html_parser.dart)
Parses HTML strings into `ComponentNode` trees, flattens inline CSS styles, and classifies tags based on rules.

#### [NEW] [svg_parser.dart](file:///d:/Idea-SAAS/convert_gen/lib/core/parsers/svg_parser.dart)
Parses SVG paths and shapes and outputs `CustomPaint` layouts.

#### [NEW] [figma_parser.dart](file:///d:/Idea-SAAS/convert_gen/lib/core/parsers/figma_parser.dart)
Interfaces with the Figma REST API to fetch nodes and construct components.

---

### Local AI Service (llama.cpp FFI)

The core AI engine loaded directly via C-bindings.

#### [NEW] [llama_ffi.dart](file:///d:/Idea-SAAS/convert_gen/lib/core/ai/llama_ffi.dart)
FFI bindings to open llama libraries and run inference inside a separate Isolate.

#### [NEW] [prompt_builder.dart](file:///d:/Idea-SAAS/convert_gen/lib/core/ai/prompt_builder.dart)
Formats prompts with Material 3 instruction rules, RTL support, and few-shot examples.

#### [NEW] [ai_service.dart](file:///d:/Idea-SAAS/convert_gen/lib/core/ai/ai_service.dart)
High-level service routing generation requests to FFI, with fallback to a rule-based compiler if the model is not loaded.

---

### Core Services

#### [NEW] [file_service.dart](file:///d:/Idea-SAAS/convert_gen/lib/core/services/file_service.dart)
Reading and writing files on the local filesystem.

#### [NEW] [export_service.dart](file:///d:/Idea-SAAS/convert_gen/lib/core/services/export_service.dart)
Bundles code into `.dart` files or standard `.zip` files.

---

### Application Shell & Themes

#### [NEW] [theme.dart](file:///d:/Idea-SAAS/convert_gen/lib/app/theme.dart)
Enforces the strict dark theme as defined in `AGENTS.md`.

#### [NEW] [router.dart](file:///d:/Idea-SAAS/convert_gen/lib/app/router.dart)
GoRouter configurations mapping settings, gallery, canvas, and main editor workspace.

#### [MODIFY] [main.dart](file:///d:/Idea-SAAS/convert_gen/lib/main.dart)
Configures window manager, registers dependency injection via `GetIt`, and sets up the application entry point.

---

### Presentation Features (Blocs & Screens)

#### [NEW] [import/](file:///d:/Idea-SAAS/convert_gen/lib/features/import/)
File dragging interface and upload flow.

#### [NEW] [gallery/](file:///d:/Idea-SAAS/convert_gen/lib/features/gallery/)
Displays parsed/rendered components in a card grid.

#### [NEW] [inspector/](file:///d:/Idea-SAAS/convert_gen/lib/features/inspector/)
3-panel workspace: code viewer (with syntax highlighting), visual preview panel, and property editor.

#### [NEW] [canvas/](file:///d:/Idea-SAAS/convert_gen/lib/features/canvas/)
2D UI painter editor mapping drew shapes into `ComponentNode` trees.

#### [NEW] [canvas_3d/](file:///d:/Idea-SAAS/convert_gen/lib/features/canvas_3d/)
Interactive three_js webview/canvas.

#### [NEW] [design_system/](file:///d:/Idea-SAAS/convert_gen/lib/features/design_system/)
Token generator and code customizer.

#### [NEW] [settings/](file:///d:/Idea-SAAS/convert_gen/lib/features/settings/)
Manages local model GGUF downloads and app configuration.

---

## Verification Plan

### Automated Tests
- Run parser unit tests:
  `flutter test test/parsers/html_parser_test.dart`
  `flutter test test/parsers/svg_parser_test.dart`
- Run prompt builder unit tests:
  `flutter test test/ai/prompt_builder_test.dart`
- Run general project analyzer checks:
  `flutter analyze`

### Manual Verification
- Verify that the window launches with minimum dimensions of 1280x720.
- Verify resizable panels on the inspector screen using drag handles.
- Test drag-and-drop of an HTML file.
- Verify keyboard shortcuts (Ctrl+O, Ctrl+K, Ctrl+Enter, F11, etc.) respond appropriately.
- Test generating widgets using fallback compiler when model GGUF is missing.
