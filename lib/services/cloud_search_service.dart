import 'dart:async';
import '../models/cloud_file.dart';
import 'drive_service.dart';
import 'dropbox_service.dart';
import 'onedrive_service.dart';

/// Busca arquivos em todos os provedores de nuvem conectados.
class CloudSearchService {
  static Future<List<CloudFile>> searchAll(String query) async {
    final results = <CloudFile>[];

    await Future.wait([
      DriveService.searchFiles(query).then((r) => results.addAll(r)),
      DropboxService.searchFiles(query).then((r) => results.addAll(r)),
      OneDriveService.searchFiles(query).then((r) => results.addAll(r)),
    ]);

    // Ordena por nome
    results.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return results;
  }

  /// Lista a raiz de cada provedor conectado.
  static Future<List<CloudFile>> listDriveRoot() => DriveService.listFolder();
  static Future<List<CloudFile>> listDropboxRoot() => DropboxService.listFolder();
  static Future<List<CloudFile>> listOneDriveRoot() => OneDriveService.listFolder();

  /// Lista o conteúdo de uma pasta específica de um provedor.
  static Future<List<CloudFile>> listDriveFolder(String? parentId) =>
      DriveService.listFolder(parentId: parentId);
  static Future<List<CloudFile>> listDropboxFolder(String? path) =>
      DropboxService.listFolder(path: path);
  static Future<List<CloudFile>> listOneDriveFolder(String? itemId) =>
      OneDriveService.listFolder(itemId: itemId);
}
