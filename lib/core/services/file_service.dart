import 'dart:io';

/// Local filesystem access service using dart:io.
class FileService {
  /// Reads a file's content as a string.
  Future<String> readFile(String filePath) async {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw FileSystemException('File does not exist', filePath);
    }
    return await file.readAsString();
  }

  /// Writes string content to a file. Creates parent directories if missing.
  Future<void> writeFile(String filePath, String content) async {
    final file = File(filePath);
    if (!file.parent.existsSync()) {
      file.parent.createSync(recursive: true);
    }
    await file.writeAsString(content);
  }

  /// Verifies if a file exists.
  Future<bool> fileExists(String filePath) async {
    return File(filePath).existsSync();
  }

  /// Lists all files inside a directory.
  Future<List<String>> listFiles(String dirPath) async {
    final dir = Directory(dirPath);
    if (!dir.existsSync()) {
      return [];
    }
    final List<String> filePaths = [];
    await for (final entity in dir.list(recursive: false)) {
      if (entity is File) {
        filePaths.add(entity.path);
      }
    }
    return filePaths;
  }
}
