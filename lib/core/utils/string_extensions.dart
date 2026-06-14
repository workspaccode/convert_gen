/// String extensions for formatting tag names to dart casing standards.
extension StringExtensions on String {
  /// Converts string to PascalCase (e.g., 'my-class-name' -> 'MyClassName').
  String toPascalCase() {
    if (isEmpty) return '';

    // Split by non-alphanumeric characters or capitals (camelCase)
    final words = split(RegExp(r'[\s\-_]+'));
    final buffer = StringBuffer();

    for (final word in words) {
      if (word.isEmpty) continue;
      buffer.write(word[0].toUpperCase());
      buffer.write(word.substring(1).toLowerCase());
    }

    return buffer.toString();
  }

  /// Converts string to camelCase (e.g., 'my-class-name' -> 'myClassName').
  String toCamelCase() {
    final pascal = toPascalCase();
    if (pascal.isEmpty) return '';
    return pascal[0].toLowerCase() + pascal.substring(1);
  }

  /// Converts string to snake_case (e.g., 'MyClassName' -> 'my_class_name').
  String toSnakeCase() {
    if (isEmpty) return '';

    final pattern = RegExp(r'(?<=[a-z])(?=[A-Z])|[\s\-_]+');
    final parts = split(pattern);

    return parts.map((part) => part.toLowerCase()).join('_');
  }
}
