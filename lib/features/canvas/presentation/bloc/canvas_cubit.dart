import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/models/component_node.dart';

enum CanvasTool { pointer, rectangle, circle, text, container }

/// Representation of a shapes object on the 2D canvas workspace.
class CanvasElement extends Equatable {
  final String id;
  final String name;
  final double x;
  final double y;
  final double width;
  final double height;
  final CanvasTool type;
  final String fillColorHex;
  final String? strokeColorHex;
  final double? borderRadius;
  final String? textContent;
  final String? flexDirection; // 'row' or 'column'

  const CanvasElement({
    required this.id,
    required this.name,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.type,
    this.fillColorHex = '#7C6AF7',
    this.strokeColorHex,
    this.borderRadius,
    this.textContent,
    this.flexDirection = 'column',
  });

  CanvasElement copyWith({
    String? name,
    double? x,
    double? y,
    double? width,
    double? height,
    CanvasTool? type,
    String? fillColorHex,
    String? strokeColorHex,
    double? borderRadius,
    String? textContent,
    String? flexDirection,
  }) {
    return CanvasElement(
      id: id,
      name: name ?? this.name,
      x: x ?? this.x,
      y: y ?? this.y,
      width: width ?? this.width,
      height: height ?? this.height,
      type: type ?? this.type,
      fillColorHex: fillColorHex ?? this.fillColorHex,
      strokeColorHex: strokeColorHex ?? this.strokeColorHex,
      borderRadius: borderRadius ?? this.borderRadius,
      textContent: textContent ?? this.textContent,
      flexDirection: flexDirection ?? this.flexDirection,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    x,
    y,
    width,
    height,
    type,
    fillColorHex,
    strokeColorHex,
    borderRadius,
    textContent,
    flexDirection,
  ];
}

// States
class CanvasState extends Equatable {
  final List<CanvasElement> elements;
  final CanvasElement? selectedElement;
  final CanvasTool activeTool;
  final List<List<CanvasElement>> undoStack;
  final List<List<CanvasElement>> redoStack;

  const CanvasState({
    required this.elements,
    this.selectedElement,
    this.activeTool = CanvasTool.pointer,
    this.undoStack = const [],
    this.redoStack = const [],
  });

  CanvasState copyWith({
    List<CanvasElement>? elements,
    CanvasElement? selectedElement,
    CanvasTool? activeTool,
    List<List<CanvasElement>>? undoStack,
    List<List<CanvasElement>>? redoStack,
    bool clearSelection = false,
  }) {
    return CanvasState(
      elements: elements ?? this.elements,
      selectedElement: clearSelection
          ? null
          : (selectedElement ?? this.selectedElement),
      activeTool: activeTool ?? this.activeTool,
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
    );
  }

  @override
  List<Object?> get props => [
    elements,
    selectedElement,
    activeTool,
    undoStack,
    redoStack,
  ];
}

// Cubit
class CanvasCubit extends Cubit<CanvasState> {
  final _uuid = const Uuid();

  CanvasCubit() : super(const CanvasState(elements: []));

  /// Adds a new element to the canvas and records history.
  void addElement(CanvasTool tool, double x, double y) {
    // Record current state for undo
    final updatedUndo = List<List<CanvasElement>>.from(state.undoStack)
      ..add(state.elements);

    final id = _uuid.v4();
    final name = '${tool.name}_${state.elements.length + 1}';

    final newElement = CanvasElement(
      id: id,
      name: name,
      x: x,
      y: y,
      width: tool == CanvasTool.text ? 150 : 100,
      height: tool == CanvasTool.text ? 40 : 100,
      type: tool,
      fillColorHex: tool == CanvasTool.text ? '#F0F0FF' : '#7C6AF7',
      textContent: tool == CanvasTool.text ? 'Double-click to edit' : null,
      borderRadius: tool == CanvasTool.circle ? 50 : 8,
    );

    final List<CanvasElement> nextElements = List.from(state.elements)
      ..add(newElement);

    emit(
      state.copyWith(
        elements: nextElements,
        selectedElement: newElement,
        undoStack: updatedUndo,
        redoStack: const [], // Clear redo stack on new action
      ),
    );
  }

  /// Selects an element on the canvas.
  void selectElement(CanvasElement element) {
    emit(state.copyWith(selectedElement: element));
  }

  /// Deselects any selected elements.
  void deselectAll() {
    emit(state.copyWith(clearSelection: true));
  }

  /// Changes the active editor draw tool.
  void setTool(CanvasTool tool) {
    emit(state.copyWith(activeTool: tool));
  }

  /// Updates element properties (such as width, height, colors) and registers undo history.
  void updateElementProperties(CanvasElement updated) {
    final updatedUndo = List<List<CanvasElement>>.from(state.undoStack)
      ..add(state.elements);

    final nextElements = state.elements
        .map((e) => e.id == updated.id ? updated : e)
        .toList();

    emit(
      state.copyWith(
        elements: nextElements,
        selectedElement: updated,
        undoStack: updatedUndo,
        redoStack: const [],
      ),
    );
  }

  /// Duplicates the selected canvas element.
  void duplicateSelectedElement() {
    if (state.selectedElement == null) return;

    final updatedUndo = List<List<CanvasElement>>.from(state.undoStack)
      ..add(state.elements);
    final target = state.selectedElement!;
    final nextId = _uuid.v4();
    final duplicate = target.copyWith(
      x: target.x + 20,
      y: target.y + 20,
      name: '${target.name}_copy',
    );

    // Inject the new ID
    final finalDuplicate = CanvasElement(
      id: nextId,
      name: duplicate.name,
      x: duplicate.x,
      y: duplicate.y,
      width: duplicate.width,
      height: duplicate.height,
      type: duplicate.type,
      fillColorHex: duplicate.fillColorHex,
      strokeColorHex: duplicate.strokeColorHex,
      borderRadius: duplicate.borderRadius,
      textContent: duplicate.textContent,
      flexDirection: duplicate.flexDirection,
    );

    final nextElements = List<CanvasElement>.from(state.elements)
      ..add(finalDuplicate);

    emit(
      state.copyWith(
        elements: nextElements,
        selectedElement: finalDuplicate,
        undoStack: updatedUndo,
        redoStack: const [],
      ),
    );
  }

  /// Triggers undo operation.
  void undo() {
    if (state.undoStack.isEmpty) return;

    final nextElements = state.undoStack.last;
    final nextUndo = List<List<CanvasElement>>.from(state.undoStack)
      ..removeLast();
    final nextRedo = List<List<CanvasElement>>.from(state.redoStack)
      ..add(state.elements);

    emit(
      state.copyWith(
        elements: nextElements,
        undoStack: nextUndo,
        redoStack: nextRedo,
        clearSelection: true,
      ),
    );
  }

  /// Triggers redo operation.
  void redo() {
    if (state.redoStack.isEmpty) return;

    final nextElements = state.redoStack.last;
    final nextRedo = List<List<CanvasElement>>.from(state.redoStack)
      ..removeLast();
    final nextUndo = List<List<CanvasElement>>.from(state.undoStack)
      ..add(state.elements);

    emit(
      state.copyWith(
        elements: nextElements,
        undoStack: nextUndo,
        redoStack: nextRedo,
        clearSelection: true,
      ),
    );
  }

  /// Converts the current canvas elements to a unified hierarchy tree.
  ComponentNode exportToComponentNode() {
    if (state.elements.isEmpty) {
      return const ComponentNode(
        id: 'canvas_root',
        name: 'CanvasRoot',
        type: ComponentType.container,
        styles: ComponentStyles(),
      );
    }

    // Map each canvas shape to a ComponentNode
    final List<ComponentNode> children = state.elements.map((el) {
      ComponentType cType = ComponentType.container;
      switch (el.type) {
        case CanvasTool.rectangle:
          cType = ComponentType.container;
          break;
        case CanvasTool.circle:
          cType = ComponentType.container;
          break;
        case CanvasTool.text:
          cType = ComponentType.text;
          break;
        case CanvasTool.container:
          cType = ComponentType.container;
          break;
        default:
          cType = ComponentType.container;
          break;
      }

      return ComponentNode(
        id: el.id,
        name: el.name,
        type: cType,
        styles: ComponentStyles(
          width: el.width,
          height: el.height,
          backgroundColor: el.fillColorHex,
          borderColor: el.strokeColorHex,
          borderRadius: el.borderRadius,
          display: el.type == CanvasTool.container ? 'flex' : null,
          flexDirection: el.flexDirection,
        ),
        textContent: el.textContent,
      );
    }).toList();

    return ComponentNode(
      id: 'canvas_root',
      name: 'CanvasRoot',
      type: ComponentType.container,
      styles: const ComponentStyles(
        width: 800,
        height: 600,
        backgroundColor: '#0A0A0F',
      ),
      children: children,
    );
  }
}
