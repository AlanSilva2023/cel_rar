import 'dart:io';
import 'package:archive/archive.dart';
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

  /// Lista arquivos ZIP disponíveis no diretório de documentos do app.
  static Future<List<File>> listZipFiles() async {
    final dir = await getApplicationDocumentsDirectory();
    if (!await dir.exists()) return [];
    return dir
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.zip'))
        .toList();
  }

  /// Lista todos os arquivos no diretório de documentos do app.
  static Future<List<FileSystemEntity>> listDirectoryFiles() async {
    final dir = await getApplicationDocumentsDirectory();
    if (!await dir.exists()) return [];
    return dir.listSync().toList();
  }
}
