import 'package:equatable/equatable.dart';

/// Supported types of widgets in the application layout hierarchy.
enum ComponentType {
  button,
  input,
  navbar,
  image,
  heading,
  text,
  form,
  list,
  card,
  container;

  /// Get a human-readable display name.
  String get displayName {
    switch (this) {
      case ComponentType.button:
        return 'Button';
      case ComponentType.input:
        return 'Input Field';
      case ComponentType.navbar:
        return 'Navigation Bar';
      case ComponentType.image:
        return 'Image';
      case ComponentType.heading:
        return 'Heading';
      case ComponentType.text:
        return 'Text Block';
      case ComponentType.form:
        return 'Form Container';
      case ComponentType.list:
        return 'List View';
      case ComponentType.card:
        return 'Card Panel';
      case ComponentType.container:
        return 'Container';
    }
  }
}

/// Representation of CSS/HTML or canvas-drawn styles.
class ComponentStyles extends Equatable {
  final String? backgroundColor;
  final String? textColor;
  final double? fontSize;
  final String? fontWeight;
  final double? padding;
  final double? margin;
  final double? width;
  final double? height;
  final double? borderRadius;
  final String? borderColor;
  final double? borderWidth;
  final String? display;
  final String? flexDirection;
  final String? justifyContent;
  final String? alignItems;

  const ComponentStyles({
    this.backgroundColor,
    this.textColor,
    this.fontSize,
    this.fontWeight,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.borderRadius,
    this.borderColor,
    this.borderWidth,
    this.display,
    this.flexDirection,
    this.justifyContent,
    this.alignItems,
  });

  /// Factory for empty styles.
  factory ComponentStyles.empty() => const ComponentStyles();

  /// Converts style parameters to a format suitable for the AI prompt.
  String toPromptString() {
    final buffer = StringBuffer();
    if (backgroundColor != null) {
      buffer.write('background-color: $backgroundColor; ');
    }
    if (textColor != null) {
      buffer.write('color: $textColor; ');
    }
    if (fontSize != null) {
      buffer.write('font-size: ${fontSize}px; ');
    }
    if (fontWeight != null) {
      buffer.write('font-weight: $fontWeight; ');
    }
    if (padding != null) {
      buffer.write('padding: ${padding}px; ');
    }
    if (margin != null) {
      buffer.write('margin: ${margin}px; ');
    }
    if (width != null) {
      buffer.write('width: ${width}px; ');
    }
    if (height != null) {
      buffer.write('height: ${height}px; ');
    }
    if (borderRadius != null) {
      buffer.write('border-radius: ${borderRadius}px; ');
    }
    if (borderColor != null) {
      buffer.write('border-color: $borderColor; ');
    }
    if (borderWidth != null) {
      buffer.write('border-width: ${borderWidth}px; ');
    }
    if (display != null) {
      buffer.write('display: $display; ');
    }
    if (flexDirection != null) {
      buffer.write('flex-direction: $flexDirection; ');
    }
    if (justifyContent != null) {
      buffer.write('justify-content: $justifyContent; ');
    }
    if (alignItems != null) {
      buffer.write('align-items: $alignItems; ');
    }
    return buffer.toString().trim();
  }

  /// Creates a copy of the styles with updated values.
  ComponentStyles copyWith({
    String? backgroundColor,
    String? textColor,
    double? fontSize,
    String? fontWeight,
    double? padding,
    double? margin,
    double? width,
    double? height,
    double? borderRadius,
    String? borderColor,
    double? borderWidth,
    String? display,
    String? flexDirection,
    String? justifyContent,
    String? alignItems,
  }) {
    return ComponentStyles(
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textColor: textColor ?? this.textColor,
      fontSize: fontSize ?? this.fontSize,
      fontWeight: fontWeight ?? this.fontWeight,
      padding: padding ?? this.padding,
      margin: margin ?? this.margin,
      width: width ?? this.width,
      height: height ?? this.height,
      borderRadius: borderRadius ?? this.borderRadius,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      display: display ?? this.display,
      flexDirection: flexDirection ?? this.flexDirection,
      justifyContent: justifyContent ?? this.justifyContent,
      alignItems: alignItems ?? this.alignItems,
    );
  }

  /// Deserialize from JSON maps.
  factory ComponentStyles.fromJson(Map<String, dynamic> json) {
    return ComponentStyles(
      backgroundColor: json['backgroundColor'] as String?,
      textColor: json['textColor'] as String?,
      fontSize: (json['fontSize'] as num?)?.toDouble(),
      fontWeight: json['fontWeight'] as String?,
      padding: (json['padding'] as num?)?.toDouble(),
      margin: (json['margin'] as num?)?.toDouble(),
      width: (json['width'] as num?)?.toDouble(),
      height: (json['height'] as num?)?.toDouble(),
      borderRadius: (json['borderRadius'] as num?)?.toDouble(),
      borderColor: json['borderColor'] as String?,
      borderWidth: (json['borderWidth'] as num?)?.toDouble(),
      display: json['display'] as String?,
      flexDirection: json['flexDirection'] as String?,
      justifyContent: json['justifyContent'] as String?,
      alignItems: json['alignItems'] as String?,
    );
  }

  /// Serialize to JSON maps.
  Map<String, dynamic> toJson() {
    return {
      'backgroundColor': backgroundColor,
      'textColor': textColor,
      'fontSize': fontSize,
      'fontWeight': fontWeight,
      'padding': padding,
      'margin': margin,
      'width': width,
      'height': height,
      'borderRadius': borderRadius,
      'borderColor': borderColor,
      'borderWidth': borderWidth,
      'display': display,
      'flexDirection': flexDirection,
      'justifyContent': justifyContent,
      'alignItems': alignItems,
    };
  }

  @override
  List<Object?> get props => [
    backgroundColor,
    textColor,
    fontSize,
    fontWeight,
    padding,
    margin,
    width,
    height,
    borderRadius,
    borderColor,
    borderWidth,
    display,
    flexDirection,
    justifyContent,
    alignItems,
  ];
}

/// Core component representation, structured as an AST node.
class ComponentNode extends Equatable {
  final String id;
  final String name;
  final ComponentType type;
  final ComponentStyles styles;
  final List<ComponentNode> children;
  final String? textContent; // For text-based components

  const ComponentNode({
    required this.id,
    required this.name,
    required this.type,
    required this.styles,
    this.children = const [],
    this.textContent,
  });

  /// Creates a copy of the component node with updated values.
  ComponentNode copyWith({
    String? id,
    String? name,
    ComponentType? type,
    ComponentStyles? styles,
    List<ComponentNode>? children,
    String? textContent,
  }) {
    return ComponentNode(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      styles: styles ?? this.styles,
      children: children ?? this.children,
      textContent: textContent ?? this.textContent,
    );
  }

  /// Deserialize from JSON maps.
  factory ComponentNode.fromJson(Map<String, dynamic> json) {
    return ComponentNode(
      id: json['id'] as String,
      name: json['name'] as String,
      type: ComponentType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ComponentType.container,
      ),
      styles: ComponentStyles.fromJson(json['styles'] as Map<String, dynamic>),
      children:
          (json['children'] as List<dynamic>?)
              ?.map((e) => ComponentNode.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      textContent: json['textContent'] as String?,
    );
  }

  /// Serialize to JSON maps.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'styles': styles.toJson(),
      'children': children.map((e) => e.toJson()).toList(),
      'textContent': textContent,
    };
  }

  @override
  List<Object?> get props => [id, name, type, styles, children, textContent];
}
