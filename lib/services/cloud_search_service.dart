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

  static Future<List<CloudFile>> listDrive() => DriveService.listFiles();
  static Future<List<CloudFile>> listDropbox() => DropboxService.listFiles();
  static Future<List<CloudFile>> listOneDrive() => OneDriveService.listFiles();
}
