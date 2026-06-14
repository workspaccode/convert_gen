import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:convert_gen/app/theme.dart';
import '../bloc/canvas_cubit.dart';

/// Screen hosting the 2D visual editor canvas, layout generator, and undo/redo history.
class CanvasScreen extends StatefulWidget {
  const CanvasScreen({super.key});

  @override
  State<CanvasScreen> createState() => _CanvasScreenState();
}

class _CanvasScreenState extends State<CanvasScreen> {
  final FocusNode _keyboardFocusNode = FocusNode();

  /// Handle canvas key commands
  void _handleKeyEvent(
    KeyEvent event,
    CanvasCubit cubit,
    BuildContext context,
  ) {
    if (event is KeyDownEvent) {
      final isControl = HardwareKeyboard.instance.isControlPressed;

      // Ctrl + Z: Undo
      if (isControl && event.logicalKey == LogicalKeyboardKey.keyZ) {
        cubit.undo();
      }

      // Ctrl + Y: Redo
      if (isControl && event.logicalKey == LogicalKeyboardKey.keyY) {
        cubit.redo();
      }

      // Ctrl + D: Duplicate selected shape
      if (isControl && event.logicalKey == LogicalKeyboardKey.keyD) {
        cubit.duplicateSelectedElement();
      }

      // Escape: Deselect / Exit
      if (event.logicalKey == LogicalKeyboardKey.escape) {
        cubit.deselectAll();
      }
    }
  }

  @override
  void dispose() {
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CanvasCubit(),
      child: Builder(
        builder: (context) {
          final cubit = context.read<CanvasCubit>();
          final state = context.watch<CanvasCubit>().state;

          // Autofocus shortcuts
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!_keyboardFocusNode.hasFocus) {
              _keyboardFocusNode.requestFocus();
            }
          });

          return KeyboardListener(
            focusNode: _keyboardFocusNode,
            onKeyEvent: (event) => _handleKeyEvent(event, cubit, context),
            child: Scaffold(
              appBar: AppBar(
                backgroundColor: AppTheme.surfaceColor,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back, color: AppTheme.textColor),
                  onPressed: () => context.pop(),
                ),
                title: Text(
                  '2D Visual Canvas Editor',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                actions: [
                  // Undo / Redo buttons
                  IconButton(
                    icon: const Icon(Icons.undo),
                    onPressed: state.undoStack.isNotEmpty
                        ? () => cubit.undo()
                        : null,
                    tooltip: 'Undo (Ctrl+Z)',
                  ),
                  IconButton(
                    icon: const Icon(Icons.redo),
                    onPressed: state.redoStack.isNotEmpty
                        ? () => cubit.redo()
                        : null,
                    tooltip: 'Redo (Ctrl+Y)',
                  ),
                  const SizedBox(width: 16),

                  // Export Flutter code button
                  FilledButton.icon(
                    onPressed: state.elements.isEmpty
                        ? null
                        : () {
                            final componentTree = cubit.exportToComponentNode();
                            context.push('/inspector', extra: componentTree);
                          },
                    icon: const Icon(Icons.bolt, size: 16),
                    label: const Text('Export Flutter Code'),
                  ),
                  const SizedBox(width: 16),
                ],
                shape: const Border(
                  bottom: BorderSide(color: AppTheme.borderColor, width: 1.0),
                ),
              ),
              body: Row(
                children: [
                  // 1. Left Toolbar: Tool Selection
                  Container(
                    width: 72,
                    decoration: const BoxDecoration(
                      color: AppTheme.surfaceColor,
                      border: Border(
                        right: BorderSide(color: AppTheme.borderColor),
                      ),
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: 16),
                        _buildToolButton(
                          cubit,
                          CanvasTool.pointer,
                          Icons.near_me_outlined,
                          'Select Pointer',
                        ),
                        _buildToolButton(
                          cubit,
                          CanvasTool.rectangle,
                          Icons.crop_square_outlined,
                          'Rectangle shape',
                        ),
                        _buildToolButton(
                          cubit,
                          CanvasTool.circle,
                          Icons.radio_button_unchecked,
                          'Circle shape',
                        ),
                        _buildToolButton(
                          cubit,
                          CanvasTool.text,
                          Icons.title_outlined,
                          'Text box',
                        ),
                        _buildToolButton(
                          cubit,
                          CanvasTool.container,
                          Icons.view_quilt_outlined,
                          'Flex Container',
                        ),
                      ],
                    ),
                  ),

                  // 2. Center Workspace: Grid Canvas Area
                  Expanded(
                    child: GestureDetector(
                      onTapDown: (details) {
                        // Click to draw shape if an active tool is selected
                        if (state.activeTool != CanvasTool.pointer) {
                          cubit.addElement(
                            state.activeTool,
                            details.localPosition.dx - 50,
                            details.localPosition.dy - 50,
                          );
                          cubit.setTool(
                            CanvasTool.pointer,
                          ); // Reset tool to pointer after placing
                        } else {
                          cubit.deselectAll();
                        }
                      },
                      child: Container(
                        color: AppTheme.bgColor,
                        child: Stack(
                          children: [
                            // Dotted background grid simulator
                            const Positioned.fill(
                              child: CustomPaint(
                                painter: _GridPainter(isDark: true),
                              ),
                            ),

                            // Renders canvas elements
                            ...state.elements.map(
                              (el) => _buildCanvasWidget(
                                context,
                                cubit,
                                el,
                                state.selectedElement,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // 3. Right Panel: Element Properties Editor
                  Container(
                    width: 320,
                    decoration: const BoxDecoration(
                      color: AppTheme.surfaceColor,
                      border: Border(
                        left: BorderSide(color: AppTheme.borderColor),
                      ),
                    ),
                    child: state.selectedElement == null
                        ? const Center(
                            child: Text(
                              'Select an element to edit properties',
                              style: TextStyle(color: AppTheme.mutedColor),
                            ),
                          )
                        : _buildPropertiesPanel(
                            context,
                            cubit,
                            state.selectedElement!,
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

  Widget _buildToolButton(
    CanvasCubit cubit,
    CanvasTool tool,
    IconData icon,
    String tooltip,
  ) {
    final activeTool = cubit.state.activeTool;
    final isSelected = activeTool == tool;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: IconButton(
        icon: Icon(
          icon,
          color: isSelected ? AppTheme.accentColor : AppTheme.textColor,
          size: 24,
        ),
        onPressed: () => cubit.setTool(tool),
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: isSelected ? AppTheme.surface2 : Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  Widget _buildCanvasWidget(
    BuildContext context,
    CanvasCubit cubit,
    CanvasElement el,
    CanvasElement? selected,
  ) {
    final isSelected = selected?.id == el.id;
    final color = _parseColor(el.fillColorHex);

    Widget shapeWidget;
    switch (el.type) {
      case CanvasTool.circle:
        shapeWidget = Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: el.strokeColorHex != null
                ? Border.all(color: _parseColor(el.strokeColorHex!), width: 2.0)
                : null,
          ),
        );
        break;
      case CanvasTool.text:
        shapeWidget = Center(
          child: Text(
            el.textContent ?? 'Text Box',
            style: TextStyle(color: color, fontSize: 14.0),
          ),
        );
        break;
      case CanvasTool.container:
        shapeWidget = Container(
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(el.borderRadius ?? 6),
            border: Border.all(
              color: isSelected ? AppTheme.accentColor : AppTheme.borderColor,
              width: 1.5,
              style: BorderStyle.solid,
            ),
          ),
          child: Center(
            child: Icon(Icons.layers_outlined, color: color.withOpacity(0.5)),
          ),
        );
        break;
      case CanvasTool.rectangle:
      default:
        shapeWidget = Container(
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(el.borderRadius ?? 6),
            border: el.strokeColorHex != null
                ? Border.all(color: _parseColor(el.strokeColorHex!), width: 2.0)
                : null,
          ),
        );
        break;
    }

    return Positioned(
      left: el.x,
      top: el.y,
      width: el.width,
      height: el.height,
      child: GestureDetector(
        onPanUpdate: (details) {
          cubit.updateElementProperties(
            el.copyWith(x: el.x + details.delta.dx, y: el.y + details.delta.dy),
          );
        },
        onTapDown: (_) {
          cubit.selectElement(el);
        },
        child: Container(
          decoration: BoxDecoration(
            border: isSelected
                ? Border.all(color: AppTheme.accentColor, width: 2.0)
                : null,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: shapeWidget),

              // If selected, display drag handles
              if (isSelected) ...[
                // Resize Handle bottom right
                Positioned(
                  right: -4,
                  bottom: -4,
                  width: 10,
                  height: 10,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.resizeUpDown,
                    child: GestureDetector(
                      onPanUpdate: (details) {
                        cubit.updateElementProperties(
                          el.copyWith(
                            width: (el.width + details.delta.dx).clamp(
                              30.0,
                              800.0,
                            ),
                            height: (el.height + details.delta.dy).clamp(
                              20.0,
                              600.0,
                            ),
                          ),
                        );
                      },
                      child: Container(
                        decoration: const BoxDecoration(
                          color: AppTheme.accentColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPropertiesPanel(
    BuildContext context,
    CanvasCubit cubit,
    CanvasElement el,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Properties', style: Theme.of(context).textTheme.titleMedium),
            IconButton(
              icon: const Icon(
                Icons.copy,
                size: 16,
                color: AppTheme.mutedColor,
              ),
              onPressed: () => cubit.duplicateSelectedElement(),
              tooltip: 'Duplicate Shape (Ctrl+D)',
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(
          'Element Name',
          el.name,
          (val) => cubit.updateElementProperties(el.copyWith(name: val)),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildDoubleField(
                'Pos X',
                el.x,
                (val) =>
                    cubit.updateElementProperties(el.copyWith(x: val ?? el.x)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDoubleField(
                'Pos Y',
                el.y,
                (val) =>
                    cubit.updateElementProperties(el.copyWith(y: val ?? el.y)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildDoubleField(
                'Width',
                el.width,
                (val) => cubit.updateElementProperties(
                  el.copyWith(width: val ?? el.width),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDoubleField(
                'Height',
                el.height,
                (val) => cubit.updateElementProperties(
                  el.copyWith(height: val ?? el.height),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildTextField(
          'Fill Color Hex',
          el.fillColorHex,
          (val) =>
              cubit.updateElementProperties(el.copyWith(fillColorHex: val)),
        ),
        const SizedBox(height: 12),
        _buildDoubleField(
          'Border Radius',
          el.borderRadius,
          (val) =>
              cubit.updateElementProperties(el.copyWith(borderRadius: val)),
        ),

        if (el.type == CanvasTool.text) ...[
          const SizedBox(height: 12),
          _buildTextField(
            'Text Content',
            el.textContent ?? '',
            (val) =>
                cubit.updateElementProperties(el.copyWith(textContent: val)),
          ),
        ],

        if (el.type == CanvasTool.container) ...[
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: el.flexDirection,
            items: const [
              DropdownMenuItem(value: 'column', child: Text('Column layout')),
              DropdownMenuItem(value: 'row', child: Text('Row layout')),
            ],
            decoration: const InputDecoration(labelText: 'Flex Direction'),
            onChanged: (val) =>
                cubit.updateElementProperties(el.copyWith(flexDirection: val)),
          ),
        ],
      ],
    );
  }

  Widget _buildTextField(
    String label,
    String value,
    Function(String) onChanged,
  ) {
    return TextFormField(
      key: ValueKey(value),
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      onChanged: onChanged,
    );
  }

  Widget _buildDoubleField(
    String label,
    double? value,
    Function(double?) onChanged,
  ) {
    return TextFormField(
      key: ValueKey(value),
      initialValue: value != null ? value.toStringAsFixed(0) : '',
      decoration: InputDecoration(labelText: label),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: (val) => onChanged(double.tryParse(val)),
    );
  }

  Color _parseColor(String colorStr) {
    final clean = colorStr.trim();
    if (clean.startsWith('#')) {
      final hex = clean.replaceAll('#', '');
      if (hex.length == 6) return Color(int.parse('FF$hex', radix: 16));
      if (hex.length == 8) return Color(int.parse(hex, radix: 16));
    }
    switch (clean.toLowerCase()) {
      case 'red':
        return Colors.red;
      case 'blue':
        return Colors.blue;
      case 'green':
        return Colors.green;
      case 'black':
        return Colors.black;
      case 'white':
        return Colors.white;
      default:
        return AppTheme.accentColor;
    }
  }
}

/// Custom painter to draw visual grid points
class _GridPainter extends CustomPainter {
  final bool isDark;
  const _GridPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? Colors.white10 : Colors.black12
      ..strokeWidth = 1.0;

    const step = 20.0;
    for (double x = 0; x < size.width; x += step) {
      for (double y = 0; y < size.height; y += step) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
