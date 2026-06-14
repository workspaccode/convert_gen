import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:convert_gen/app/theme.dart';
import 'package:convert_gen/core/models/component_node.dart';
import '../bloc/gallery_cubit.dart';

/// Screen displaying the grid list of parsed layout nodes.
class GalleryScreen extends StatelessWidget {
  final List<ComponentNode> components;
  final String fileName;
  final bool isSvg;

  const GalleryScreen({
    super.key,
    required this.components,
    required this.fileName,
    required this.isSvg,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GalleryCubit(components),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppTheme.surfaceColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppTheme.textColor),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Component Gallery',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(
                'Imported from "$fileName"',
                style: const TextStyle(
                  color: AppTheme.mutedColor,
                  fontSize: 11.0,
                ),
              ),
            ],
          ),
          shape: const Border(
            bottom: BorderSide(color: AppTheme.borderColor, width: 1.0),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search & Filter Row
              Row(
                children: [
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        return TextField(
                          onChanged: (val) => context
                              .read<GalleryCubit>()
                              .searchComponents(val),
                          decoration: const InputDecoration(
                            hintText: 'Search component names...',
                            prefixIcon: Icon(
                              Icons.search,
                              color: AppTheme.mutedColor,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),

                  // Canvas redirection helper
                  OutlinedButton.icon(
                    onPressed: () => context.push('/canvas'),
                    icon: const Icon(Icons.brush, size: 16),
                    label: const Text('New from Canvas'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Filter Chips List row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Builder(
                  builder: (context) {
                    final state = context.watch<GalleryCubit>().state;
                    return Row(
                      children: [
                        _buildFilterChip(
                          context,
                          label: 'All Node Types',
                          isSelected: state.filterType == null,
                          onSelected: () =>
                              context.read<GalleryCubit>().filterByType(null),
                        ),
                        ...ComponentType.values.map((type) {
                          return Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: _buildFilterChip(
                              context,
                              label: type.displayName,
                              isSelected: state.filterType == type,
                              onSelected: () => context
                                  .read<GalleryCubit>()
                                  .filterByType(type),
                            ),
                          );
                        }),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Components Grid Layout
              Expanded(
                child: BlocBuilder<GalleryCubit, GalleryState>(
                  builder: (context, state) {
                    if (state.filteredComponents.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off,
                              size: 48,
                              color: AppTheme.mutedColor,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No components match your query.',
                              style: TextStyle(color: AppTheme.textColor),
                            ),
                            const SizedBox(height: 4),
                            TextButton(
                              onPressed: () {
                                context.read<GalleryCubit>().searchComponents(
                                  '',
                                );
                                context.read<GalleryCubit>().filterByType(null);
                              },
                              child: const Text('Reset filters'),
                            ),
                          ],
                        ),
                      );
                    }

                    return GridView.builder(
                      itemCount: state.filteredComponents.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 16.0,
                            crossAxisSpacing: 16.0,
                            childAspectRatio: 1.4,
                          ),
                      itemBuilder: (context, idx) {
                        final node = state.filteredComponents[idx];
                        return _buildComponentCard(context, node);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: AppTheme.accentColor.withOpacity(0.15),
      backgroundColor: AppTheme.surfaceColor,
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.accent2 : AppTheme.textColor,
        fontSize: 12.0,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      side: BorderSide(
        color: isSelected ? AppTheme.accentColor : AppTheme.borderColor,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
      showCheckmark: false,
    );
  }

  Widget _buildComponentCard(BuildContext context, ComponentNode node) {
    IconData iconData;
    switch (node.type) {
      case ComponentType.button:
        iconData = Icons.smart_button_outlined;
        break;
      case ComponentType.input:
        iconData = Icons.input_outlined;
        break;
      case ComponentType.navbar:
        iconData = Icons.web_asset_outlined;
        break;
      case ComponentType.image:
        iconData = Icons.image_outlined;
        break;
      case ComponentType.heading:
        iconData = Icons.title_outlined;
        break;
      case ComponentType.text:
        iconData = Icons.notes_outlined;
        break;
      case ComponentType.form:
        iconData = Icons.assignment_outlined;
        break;
      case ComponentType.list:
        iconData = Icons.list_alt_outlined;
        break;
      case ComponentType.card:
        iconData = Icons.wallet_membership_outlined;
        break;
      case ComponentType.container:
        iconData = Icons.crop_square_outlined;
        break;
    }

    return Card(
      color: AppTheme.surfaceColor,
      child: InkWell(
        borderRadius: BorderRadius.circular(8.0),
        onTap: () {
          // Open Inspector with this ComponentNode
          context.push('/inspector', extra: node);
        },
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(iconData, color: AppTheme.accentColor, size: 20),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.surface2,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      node.type.name,
                      style: const TextStyle(
                        fontSize: 10.0,
                        color: AppTheme.mutedColor,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                node.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14.0,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ID: ${node.id}',
                    style: const TextStyle(
                      color: AppTheme.mutedColor,
                      fontSize: 10.0,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (node.children.isNotEmpty)
                    Text(
                      '${node.children.length} Children',
                      style: const TextStyle(
                        color: AppTheme.accent2,
                        fontSize: 10.0,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
