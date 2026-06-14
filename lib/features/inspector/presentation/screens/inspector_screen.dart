import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/monokai-sublime.dart';
import 'package:go_router/go_router.dart';
import 'package:convert_gen/app/theme.dart';
import 'package:convert_gen/core/models/component_node.dart';
import 'package:convert_gen/core/widgets/native_preview.dart';
import '../bloc/inspector_cubit.dart';

/// Interactive workspace featuring a resizable 3-panel layout, properties editor, and syntax highlighted code panel.
class InspectorScreen extends StatefulWidget {
  final ComponentNode component;

  const InspectorScreen({super.key, required this.component});

  @override
  State<InspectorScreen> createState() => _InspectorScreenState();
}

class _InspectorScreenState extends State<InspectorScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FocusNode _keyboardFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  /// Copy helper to clipboard
  void _copyToClipboard(BuildContext context, String text) {
    if (text.isEmpty) return;
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Flutter code copied to clipboard!'),
        backgroundColor: AppTheme.successColor,
        duration: Duration(seconds: 2),
      ),
    );
  }

  /// Save helper trigger
  Future<void> _exportWidgetFile(
    BuildContext context,
    InspectorCubit cubit,
  ) async {
    // Save generated widget code to file
    final pathController = TextEditingController(
      text: '${widget.component.name}.dart',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.surfaceColor,
          title: const Text('Export Widget File'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter target file path (will save relative to the project root or absolute):',
                style: TextStyle(color: AppTheme.mutedColor, fontSize: 13),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pathController,
                decoration: const InputDecoration(
                  labelText: 'File Name / Path',
                  hintText: 'my_button.dart',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppTheme.mutedColor),
              ),
            ),
            FilledButton(
              onPressed: () async {
                final success = await cubit.saveCodeToFile(pathController.text);
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext);

                if (!context.mounted) return;
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Exported successfully to: ${pathController.text}',
                      ),
                      backgroundColor: AppTheme.successColor,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Failed to save file. Check paths.'),
                      backgroundColor: AppTheme.errorColor,
                    ),
                  );
                }
              },
              child: const Text('Export'),
            ),
          ],
        );
      },
    );
  }

  /// Keyboard shortcuts listener handler
  void _handleKeyEvent(
    KeyEvent event,
    InspectorCubit cubit,
    BuildContext context,
    String code,
  ) {
    if (event is KeyDownEvent) {
      final isControl = HardwareKeyboard.instance.isControlPressed;

      // Ctrl + C: Copy selected code
      if (isControl && event.logicalKey == LogicalKeyboardKey.keyC) {
        _copyToClipboard(context, code);
      }

      // Ctrl + Enter: Force code regeneration
      if (isControl && event.logicalKey == LogicalKeyboardKey.enter) {
        cubit.triggerCodeGeneration();
      }

      // Ctrl + /: Toggle right panel tabs
      if (isControl && event.logicalKey == LogicalKeyboardKey.slash) {
        _tabController.animateTo((_tabController.index + 1) % 2);
      }

      // Escape: Go back / deselect
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => InspectorCubit(initialComponent: widget.component),
      child: Builder(
        builder: (context) {
          final cubit = context.read<InspectorCubit>();
          final state = context.watch<InspectorCubit>().state;

          // Request focus for keyboard shortcuts
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!_keyboardFocusNode.hasFocus) {
              _keyboardFocusNode.requestFocus();
            }
          });

          return KeyboardListener(
            focusNode: _keyboardFocusNode,
            onKeyEvent: (event) =>
                _handleKeyEvent(event, cubit, context, state.generatedCode),
            child: Scaffold(
              appBar: AppBar(
                backgroundColor: AppTheme.surfaceColor,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppTheme.textColor),
                  onPressed: () => context.pop(),
                ),
                title: Text(
                  'Element Inspector & Generator',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      state.isDarkPreview
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      color: AppTheme.textColor,
                    ),
                    onPressed: () => cubit.togglePreviewTheme(),
                    tooltip: 'Toggle Preview Color Mode',
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: () => _exportWidgetFile(context, cubit),
                    icon: const Icon(Icons.code, size: 16),
                    label: const Text('Export .dart'),
                  ),
                  const SizedBox(width: 16),
                ],
                shape: const Border(
                  bottom: BorderSide(color: AppTheme.borderColor, width: 1.0),
                ),
              ),
              body: Row(
                children: [
                  // 1. Resizable LEFT PANEL: Elements / Layer Tree
                  Container(
                    width: state.leftPanelWidth,
                    color: AppTheme.surfaceColor,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text(
                            'Element Layers Tree',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppTheme.accent2,
                            ),
                          ),
                        ),
                        const Divider(color: AppTheme.borderColor, height: 1),
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            children: [
                              _buildTreeItem(
                                context,
                                cubit,
                                state.component,
                                0,
                                state.component,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // LEFT PANEL Resizable Drag Handle
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragUpdate: (details) {
                      cubit.updateLeftPanelWidth(
                        state.leftPanelWidth + details.delta.dx,
                      );
                    },
                    child: Container(
                      width: 4,
                      color: AppTheme.borderColor,
                      child: const MouseRegion(
                        cursor: SystemMouseCursors.resizeLeftRight,
                        child: Center(
                          child: SizedBox(
                            height: 40,
                            child: VerticalDivider(
                              width: 1,
                              color: AppTheme.mutedColor,
                              thickness: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 2. Center PANEL: Canvas / Visual Preview
                  Expanded(
                    child: Container(
                      color: AppTheme.bgColor,
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.remove_red_eye_outlined,
                                color: AppTheme.mutedColor,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Live Render Workspace',
                                style: TextStyle(color: AppTheme.mutedColor),
                              ),
                              const Spacer(),
                              if (state.isGenerating)
                                const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppTheme.accentColor,
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Canvas Wrapper
                          Expanded(
                            child: NativePreview(
                              node: state.component,
                              isDark: state.isDarkPreview,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // RIGHT PANEL Resizable Drag Handle
                  GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onHorizontalDragUpdate: (details) {
                      cubit.updateRightPanelWidth(
                        state.rightPanelWidth - details.delta.dx,
                      );
                    },
                    child: Container(
                      width: 4,
                      color: AppTheme.borderColor,
                      child: const MouseRegion(
                        cursor: SystemMouseCursors.resizeLeftRight,
                        child: Center(
                          child: SizedBox(
                            height: 40,
                            child: VerticalDivider(
                              width: 1,
                              color: AppTheme.mutedColor,
                              thickness: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3. Resizable RIGHT PANEL: Properties / Code panel
                  Container(
                    width: state.rightPanelWidth,
                    color: AppTheme.surfaceColor,
                    child: Column(
                      children: [
                        TabBar(
                          controller: _tabController,
                          indicatorColor: AppTheme.accentColor,
                          labelColor: AppTheme.accent2,
                          unselectedLabelColor: AppTheme.mutedColor,
                          tabs: const [
                            Tab(
                              text: 'Properties',
                              icon: Icon(Icons.tune, size: 18),
                            ),
                            Tab(
                              text: 'Generated Code',
                              icon: Icon(Icons.code, size: 18),
                            ),
                          ],
                        ),
                        const Divider(color: AppTheme.borderColor, height: 1),
                        Expanded(
                          child: TabBarView(
                            controller: _tabController,
                            children: [
                              // Tab 1: Properties Editor Panel
                              _buildPropertiesTab(
                                context,
                                cubit,
                                state.component,
                              ),

                              // Tab 2: Syntax Highlight Code View Panel
                              _buildCodeTab(context, state),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Renders a recursive tree list of the component hierarchy
  Widget _buildTreeItem(
    BuildContext context,
    InspectorCubit cubit,
    ComponentNode node,
    int depth,
    ComponentNode activeNode,
  ) {
    final isSelected = activeNode.id == node.id;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 8.0 + (depth * 16.0)),
          child: ListTile(
            dense: true,
            minLeadingWidth: 10,
            leading: Icon(
              node.children.isEmpty
                  ? Icons.crop_square
                  : Icons.folder_open_outlined,
              size: 14,
              color: isSelected ? AppTheme.accentColor : AppTheme.mutedColor,
            ),
            title: Text(
              node.name,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppTheme.accent2 : AppTheme.textColor,
                fontSize: 13,
              ),
            ),
            selected: isSelected,
            onTap: () {
              // Click to select/focus component
              cubit.selectComponent(node);
            },
          ),
        ),
        ...node.children.map(
          (child) =>
              _buildTreeItem(context, cubit, child, depth + 1, activeNode),
        ),
      ],
    );
  }

  /// Properties panel containing textfields to dynamically update styles
  Widget _buildPropertiesTab(
    BuildContext context,
    InspectorCubit cubit,
    ComponentNode node,
  ) {
    final styles = node.styles;

    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Text(
          'Modify Properties',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 16),

        // 1. Text content value
        _buildTextField(
          label: 'Text / Content',
          initialValue: node.textContent ?? '',
          onChanged: (val) {
            cubit.selectComponent(
              node.copyWith(textContent: val.isEmpty ? null : val),
            );
          },
        ),

        const SizedBox(height: 12),
        // 2. Width & Height
        Row(
          children: [
            Expanded(
              child: _buildDoubleField(
                label: 'Width (px)',
                initialValue: styles.width,
                onChanged: (val) {
                  cubit.updateStyles(styles.copyWith(width: val));
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDoubleField(
                label: 'Height (px)',
                initialValue: styles.height,
                onChanged: (val) {
                  cubit.updateStyles(styles.copyWith(height: val));
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
        // 3. Padding & Margin
        Row(
          children: [
            Expanded(
              child: _buildDoubleField(
                label: 'Padding (px)',
                initialValue: styles.padding,
                onChanged: (val) {
                  cubit.updateStyles(styles.copyWith(padding: val));
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDoubleField(
                label: 'Margin (px)',
                initialValue: styles.margin,
                onChanged: (val) {
                  cubit.updateStyles(styles.copyWith(margin: val));
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
        // 4. Background & Text Colors
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                label: 'BG Color Hex',
                initialValue: styles.backgroundColor ?? '',
                onChanged: (val) {
                  cubit.updateStyles(
                    styles.copyWith(backgroundColor: val.isEmpty ? null : val),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                label: 'Text Color Hex',
                initialValue: styles.textColor ?? '',
                onChanged: (val) {
                  cubit.updateStyles(
                    styles.copyWith(textColor: val.isEmpty ? null : val),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
        // 5. Border Radius & Borders
        Row(
          children: [
            Expanded(
              child: _buildDoubleField(
                label: 'Border Radius',
                initialValue: styles.borderRadius,
                onChanged: (val) {
                  cubit.updateStyles(styles.copyWith(borderRadius: val));
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildTextField(
                label: 'Border Color Hex',
                initialValue: styles.borderColor ?? '',
                onChanged: (val) {
                  cubit.updateStyles(
                    styles.copyWith(borderColor: val.isEmpty ? null : val),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),
        // 6. Layout Flex Configuration
        _buildDropdownField<String>(
          label: 'Layout Direction (Flex)',
          value: styles.flexDirection,
          items: const [
            DropdownMenuItem(value: 'column', child: Text('Column (Vertical)')),
            DropdownMenuItem(value: 'row', child: Text('Row (Horizontal)')),
          ],
          onChanged: (val) {
            cubit.updateStyles(styles.copyWith(flexDirection: val));
          },
        ),
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required String initialValue,
    required Function(String) onChanged,
  }) {
    return TextFormField(
      initialValue: initialValue,
      decoration: InputDecoration(labelText: label),
      onChanged: onChanged,
    );
  }

  Widget _buildDoubleField({
    required String label,
    required double? initialValue,
    required Function(double?) onChanged,
  }) {
    return TextFormField(
      initialValue: initialValue != null ? initialValue.toString() : '',
      decoration: InputDecoration(labelText: label),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (val) {
        onChanged(double.tryParse(val));
      },
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required Function(T?) onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      items: items,
      decoration: InputDecoration(labelText: label),
      onChanged: onChanged,
    );
  }

  /// Tab showing syntax highlighted Flutter code
  Widget _buildCodeTab(BuildContext context, InspectorState state) {
    if (state.isGenerating) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator.adaptive(),
            SizedBox(height: 12),
            Text(
              'Generating clean Flutter widgets...',
              style: TextStyle(color: AppTheme.mutedColor),
            ),
          ],
        ),
      );
    }

    if (state.generatedCode.isEmpty) {
      return const Center(
        child: Text(
          'No code generated. Click compile.',
          style: TextStyle(color: AppTheme.mutedColor),
        ),
      );
    }

    return Column(
      children: [
        // Action buttons bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          color: AppTheme.surface2,
          child: Row(
            children: [
              const Text(
                'dart',
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: AppTheme.mutedColor,
                  fontSize: 11,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(
                  Icons.copy,
                  size: 14,
                  color: AppTheme.textColor,
                ),
                onPressed: () => _copyToClipboard(context, state.generatedCode),
                tooltip: 'Copy Code (Ctrl+C)',
              ),
            ],
          ),
        ),

        // Highlighted code view
        Expanded(
          child: SingleChildScrollView(
            child: HighlightView(
              state.generatedCode,
              language: 'dart',
              theme: monokaiSublimeTheme,
              padding: const EdgeInsets.all(16),
              textStyle: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12.0,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
