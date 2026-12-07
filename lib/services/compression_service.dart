import 'dart:io';
import 'package:archive/archive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Serviço de compactação e descompactação (ZIP).
class CompressionService {
  /// Compacta uma lista de arquivos locais em um ZIP.
  static Future<File> zipFiles(List<File> files, String outputName) async {
    final dir = await getApplicationDocumentsDirectory();
    final zipPath = '${dir.path}/$outputName.zip';

    final encoder = ZipEncoder();
    final archive = Archive();

    for (final file in files) {
      final bytes = await file.readAsBytes();
      final fileName = file.path.split('/').last;
      archive.addFile(ArchiveFile(fileName, bytes.length, bytes));
    }

    final zipBytes = encoder.encode(archive)!;
    final zipFile = File(zipPath);
    await zipFile.writeAsBytes(zipBytes);
    return zipFile;
  }

  /// Descompacta um ZIP para um diretório de destino.
  static Future<Directory> unzip(File zipFile, {Directory? outputDir}) async {
    final dir = outputDir ?? await getApplicationDocumentsDirectory();
    final bytes = await zipFile.readAsBytes();

    final archive = ZipDecoder().decodeBytes(bytes);
    for (final file in archive) {
      final filePath = '${dir.path}/${file.name}';
      if (file.isFile) {
        final outFile = File(filePath);
        await outFile.create(recursive: true);
        await outFile.writeAsBytes(file.content as List<int>);
      } else {
        Directory(filePath).create(recursive: true);
      }
    }
    return dir;
  }

  /// Abre o seletor de arquivos nativo e retorna os arquivos escolhidos.
  static Future<List<File>> pickFiles({bool allowMultiple = true}) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: allowMultiple,
      type: FileType.any,
    );
    if (result == null) return [];
    return result.paths.map((p) => File(p!)).toList();
  }

  /// Abre o seletor para salvar o ZIP resultante.
  static Future<String?> saveZip() async {
    return await FilePicker.platform.saveFile(
      dialogTitle: 'Salvar ZIP como',
      fileName: 'arquivo.zip',
      allowedExtensions: ['zip'],
    );
  }
}
