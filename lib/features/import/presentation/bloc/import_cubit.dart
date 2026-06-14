import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import '../../../../core/models/component_node.dart';
import '../../../../core/parsers/html_parser.dart';
import '../../../../core/parsers/svg_parser.dart';
import '../../../../core/services/file_service.dart';

// States
abstract class ImportState extends Equatable {
  const ImportState();

  @override
  List<Object?> get props => [];
}

class ImportInitial extends ImportState {}

class ImportLoading extends ImportState {}

class ImportSuccess extends ImportState {
  final List<ComponentNode> components;
  final String fileName;
  final bool isSvg;

  const ImportSuccess({
    required this.components,
    required this.fileName,
    required this.isSvg,
  });

  @override
  List<Object?> get props => [components, fileName, isSvg];
}

class ImportError extends ImportState {
  final String message;
  const ImportError(this.message);

  @override
  List<Object?> get props => [message];
}

// Cubit
class ImportCubit extends Cubit<ImportState> {
  final FileService _fileService;

  ImportCubit({FileService? fileService})
    : _fileService = fileService ?? FileService(),
      super(ImportInitial());

  /// Triggers the FilePicker dialog to let the user select an HTML or SVG file.
  Future<void> pickAndLoadFile() async {
    emit(ImportLoading());
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['html', 'svg'],
      );

      if (result == null || result.files.isEmpty) {
        emit(ImportInitial());
        return;
      }

      final file = result.files.first;
      final path = file.path;
      if (path == null) {
        emit(const ImportError('Failed to resolve local file path.'));
        return;
      }

      await loadFileFromPath(path);
    } catch (e) {
      emit(ImportError('File pick failed: ${e.toString()}'));
    }
  }

  /// Reads and parses the file from a given absolute path.
  /// Runs parsing inside compute() isolate to comply with performance rules.
  Future<void> loadFileFromPath(String path) async {
    emit(ImportLoading());
    try {
      final content = await _fileService.readFile(path);
      final fileName = path.split(Platform.pathSeparator).last;
      final isSvg = fileName.endsWith('.svg');

      if (isSvg) {
        // Parse SVG
        final shapes = SvgParser.parse(content);
        if (shapes.isEmpty) {
          emit(
            const ImportError(
              'Failed to parse any valid shapes from SVG file.',
            ),
          );
          return;
        }

        // Convert Svg to a single custom painter component node representation
        final node = ComponentNode(
          id: 'svg_root',
          name: fileName.replaceAll('.svg', '').replaceAll('-', '_'),
          type: ComponentType
              .image, // Treated as image type but rendered via CustomPaint
          styles: const ComponentStyles(width: 300, height: 300),
          textContent:
              content, // Save SVG code in textContent for code generation
        );

        emit(
          ImportSuccess(components: [node], fileName: fileName, isSvg: true),
        );
      } else {
        // Parse HTML using compute isolate for non-blocking file processing
        final components = await compute<String, List<ComponentNode>>(
          HtmlParser.parse,
          content,
        );

        if (components.isEmpty) {
          emit(const ImportError('No components found in the HTML file.'));
          return;
        }

        emit(
          ImportSuccess(
            components: components,
            fileName: fileName,
            isSvg: false,
          ),
        );
      }
    } catch (e) {
      emit(ImportError('Failed to read or parse file: ${e.toString()}'));
    }
  }

  /// Clears the loaded file state back to initial.
  void clearImport() {
    emit(ImportInitial());
  }
}
