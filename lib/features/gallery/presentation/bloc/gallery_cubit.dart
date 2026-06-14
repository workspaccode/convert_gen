import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/models/component_node.dart';

// States
class GalleryState extends Equatable {
  final List<ComponentNode> allComponents;
  final List<ComponentNode> filteredComponents;
  final ComponentNode? selectedComponent;
  final String searchQuery;
  final ComponentType? filterType;

  const GalleryState({
    required this.allComponents,
    required this.filteredComponents,
    this.selectedComponent,
    this.searchQuery = '',
    this.filterType,
  });

  factory GalleryState.initial(List<ComponentNode> components) {
    return GalleryState(
      allComponents: components,
      filteredComponents: components,
    );
  }

  GalleryState copyWith({
    List<ComponentNode>? allComponents,
    List<ComponentNode>? filteredComponents,
    ComponentNode? selectedComponent,
    String? searchQuery,
    ComponentType? filterType,
    bool clearSelection = false,
    bool clearTypeFilter = false,
  }) {
    return GalleryState(
      allComponents: allComponents ?? this.allComponents,
      filteredComponents: filteredComponents ?? this.filteredComponents,
      selectedComponent: clearSelection
          ? null
          : (selectedComponent ?? this.selectedComponent),
      searchQuery: searchQuery ?? this.searchQuery,
      filterType: clearTypeFilter ? null : (filterType ?? this.filterType),
    );
  }

  @override
  List<Object?> get props => [
    allComponents,
    filteredComponents,
    selectedComponent,
    searchQuery,
    filterType,
  ];
}

// Cubit
class GalleryCubit extends Cubit<GalleryState> {
  GalleryCubit(List<ComponentNode> initialComponents)
    : super(GalleryState.initial(initialComponents));

  /// Selects a specific component from the gallery.
  void selectComponent(ComponentNode component) {
    emit(state.copyWith(selectedComponent: component));
  }

  /// Deselects any selected component.
  void clearSelection() {
    emit(state.copyWith(clearSelection: true));
  }

  /// Updates search text query and filters the component list.
  void searchComponents(String query) {
    emit(state.copyWith(searchQuery: query));
    _applyFilters();
  }

  /// Filters components by ComponentType.
  void filterByType(ComponentType? type) {
    if (type == null) {
      emit(state.copyWith(clearTypeFilter: true));
    } else {
      emit(state.copyWith(filterType: type));
    }
    _applyFilters();
  }

  void _applyFilters() {
    List<ComponentNode> results = state.allComponents;

    // Search query check
    if (state.searchQuery.isNotEmpty) {
      final query = state.searchQuery.toLowerCase();
      results = results.where((c) {
        return c.name.toLowerCase().contains(query) ||
            c.type.name.toLowerCase().contains(query);
      }).toList();
    }

    // Type filter check
    if (state.filterType != null) {
      results = results.where((c) => c.type == state.filterType).toList();
    }

    emit(state.copyWith(filteredComponents: results));
  }
}
