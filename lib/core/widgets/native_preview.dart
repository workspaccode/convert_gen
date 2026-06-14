import 'package:flutter/material.dart';
import '../../../../core/models/component_node.dart';

/// Renders a ComponentNode tree as live Flutter widgets for workspace previews.
class NativePreview extends StatelessWidget {
  final ComponentNode node;
  final bool isDark;

  const NativePreview({super.key, required this.node, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F0F15) : const Color(0xFFF5F5FA),
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: isDark ? const Color(0xFF20202F) : const Color(0xFFE0E0EA),
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: _buildWidget(context, node),
          ),
        ),
      ),
    );
  }

  Widget _buildWidget(BuildContext context, ComponentNode item) {
    final styles = item.styles;

    // Parse margins
    final margin = styles.margin != null
        ? EdgeInsets.all(styles.margin!)
        : EdgeInsets.zero;

    // Parse paddings
    final padding = styles.padding != null
        ? EdgeInsets.all(styles.padding!)
        : EdgeInsets.zero;

    // Parse colors
    final bgColor = styles.backgroundColor != null
        ? _parseColor(styles.backgroundColor!)
        : Colors.transparent;

    final txtColor = styles.textColor != null
        ? _parseColor(styles.textColor!)
        : (isDark ? Colors.white : Colors.black);

    final borderColor = styles.borderColor != null
        ? _parseColor(styles.borderColor!)
        : Colors.transparent;

    // Build children layout
    Widget? layoutChild;
    if (item.children.isNotEmpty) {
      final flexChildren = item.children
          .map((c) => _buildWidget(context, c))
          .toList();

      final mainAlign = _mapJustifyContent(styles.justifyContent);
      final crossAlign = _mapAlignItems(styles.alignItems);

      if (styles.flexDirection == 'row') {
        layoutChild = Row(
          mainAxisAlignment: mainAlign,
          crossAxisAlignment: crossAlign,
          mainAxisSize: MainAxisSize.min,
          children: flexChildren,
        );
      } else {
        layoutChild = Column(
          mainAxisAlignment: mainAlign,
          crossAxisAlignment: crossAlign,
          mainAxisSize: MainAxisSize.min,
          children: flexChildren,
        );
      }
    }

    // Build specific node types
    switch (item.type) {
      case ComponentType.button:
        return Padding(
          padding: margin,
          child: FilledButton(
            onPressed: () {},
            style: FilledButton.styleFrom(
              backgroundColor: bgColor == Colors.transparent
                  ? Theme.of(context).primaryColor
                  : bgColor,
              foregroundColor: txtColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(styles.borderRadius ?? 6.0),
              ),
            ),
            child: Text(item.textContent ?? 'Button'),
          ),
        );

      case ComponentType.input:
        return Padding(
          padding: margin,
          child: SizedBox(
            width: styles.width ?? 200,
            child: TextField(
              decoration: InputDecoration(
                hintText: item.textContent ?? item.name,
                hintStyle: TextStyle(
                  color: isDark ? Colors.white38 : Colors.black38,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    styles.borderRadius ?? 6.0,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              enabled: false,
            ),
          ),
        );

      case ComponentType.text:
      case ComponentType.heading:
        final isHeading = item.type == ComponentType.heading;
        return Padding(
          padding: margin,
          child: Text(
            item.textContent ?? 'Text Block',
            style: TextStyle(
              color: txtColor,
              fontSize: styles.fontSize ?? (isHeading ? 22 : 14),
              fontWeight: isHeading
                  ? FontWeight.bold
                  : (styles.fontWeight == 'bold'
                        ? FontWeight.bold
                        : FontWeight.normal),
            ),
          ),
        );

      case ComponentType.image:
        return Padding(
          padding: margin,
          child: Container(
            width: styles.width ?? 120,
            height: styles.height ?? 120,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E1E2A) : const Color(0xFFE5E5F0),
              borderRadius: BorderRadius.circular(styles.borderRadius ?? 6.0),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.black12,
              ),
            ),
            child: const Icon(Icons.image, color: Colors.grey),
          ),
        );

      case ComponentType.navbar:
        return Container(
          margin: margin,
          padding: padding,
          width: styles.width ?? double.infinity,
          height: styles.height ?? 56,
          decoration: BoxDecoration(
            color: bgColor == Colors.transparent
                ? (isDark ? const Color(0xFF181824) : const Color(0xFFEEEEF5))
                : bgColor,
            border: Border(
              bottom: BorderSide(
                color: isDark ? Colors.white10 : Colors.black12,
              ),
            ),
          ),
          child: layoutChild ?? const SizedBox.shrink(),
        );

      case ComponentType.card:
        return Card(
          margin: margin,
          color: bgColor == Colors.transparent
              ? (isDark ? const Color(0xFF151520) : Colors.white)
              : bgColor,
          shape: RoundedRectangleBorder(
            side: BorderSide(
              color: borderColor == Colors.transparent
                  ? (isDark ? Colors.white10 : Colors.black12)
                  : borderColor,
            ),
            borderRadius: BorderRadius.circular(styles.borderRadius ?? 8.0),
          ),
          child: Padding(
            padding: padding == EdgeInsets.zero
                ? const EdgeInsets.all(16.0)
                : padding,
            child: layoutChild ?? const SizedBox.shrink(),
          ),
        );

      case ComponentType.list:
        return Padding(
          padding: margin,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: item.children
                .map((c) => _buildWidget(context, c))
                .toList(),
          ),
        );

      case ComponentType.form:
      case ComponentType.container:
        return Container(
          margin: margin,
          padding: padding,
          width: styles.width,
          height: styles.height,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: styles.borderRadius != null
                ? BorderRadius.circular(styles.borderRadius!)
                : null,
            border: styles.borderColor != null
                ? Border.all(
                    color: borderColor,
                    width: styles.borderWidth ?? 1.0,
                  )
                : null,
          ),
          child: layoutChild ?? const SizedBox.shrink(),
        );
    }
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
      case 'transparent':
        return Colors.transparent;
      default:
        return Colors.transparent;
    }
  }

  MainAxisAlignment _mapJustifyContent(String? val) {
    switch (val) {
      case 'center':
        return MainAxisAlignment.center;
      case 'flex-end':
        return MainAxisAlignment.end;
      case 'space-between':
        return MainAxisAlignment.spaceBetween;
      case 'space-around':
        return MainAxisAlignment.spaceAround;
      case 'space-evenly':
        return MainAxisAlignment.spaceEvenly;
      default:
        return MainAxisAlignment.start;
    }
  }

  CrossAxisAlignment _mapAlignItems(String? val) {
    switch (val) {
      case 'center':
        return CrossAxisAlignment.center;
      case 'flex-end':
        return CrossAxisAlignment.end;
      case 'stretch':
        return CrossAxisAlignment.stretch;
      default:
        return CrossAxisAlignment.start;
    }
  }
}
