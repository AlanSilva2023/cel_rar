import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/cloud_file.dart';
import 'auth_service.dart';

/// Serviço de busca e download de arquivos no Google Drive (API REST v3).
class DriveService {
  static const _baseUrl = 'https://www.googleapis.com/drive/v3';

  static Future<List<CloudFile>> listFiles({int pageSize = 50}) async {
    final token = await AuthService.getDriveToken();
    if (token == null) return [];

    final res = await http.get(
      Uri.parse(
          '$_baseUrl/files?pageSize=$pageSize&fields=files(id,name,mimeType,size,webViewLink,modifiedTime),nextPageToken'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode != 200) return [];

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final files = data['files'] as List? ?? [];

    return files.map((f) {
      return CloudFile(
        id: f['id'] ?? '',
        name: f['name'] ?? '',
        mimeType: f['mimeType'],
        size: int.tryParse((f['size'] ?? '0').toString()) ?? 0,
        provider: 'drive',
        webViewLink: f['webViewLink'],
        modifiedTime: f['modifiedTime'] != null
            ? DateTime.tryParse(f['modifiedTime'])
            : null,
      );
    }).where((f) => !f.isFolder).toList();
  }

  static Future<List<CloudFile>> searchFiles(String query) async {
    final token = await AuthService.getDriveToken();
    if (token == null) return [];

    final encoded = Uri.encodeComponent("name contains '$query' and trashed = false");
    final res = await http.get(
      Uri.parse(
          '$_baseUrl/files?q=$encoded&pageSize=50&fields=files(id,name,mimeType,size,webViewLink,modifiedTime)'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode != 200) return [];

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final files = data['files'] as List? ?? [];

    return files.map((f) {
      return CloudFile(
        id: f['id'] ?? '',
        name: f['name'] ?? '',
        mimeType: f['mimeType'],
        size: int.tryParse((f['size'] ?? '0').toString()) ?? 0,
        provider: 'drive',
        webViewLink: f['webViewLink'],
        modifiedTime: f['modifiedTime'] != null
            ? DateTime.tryParse(f['modifiedTime'])
            : null,
      );
    }).where((f) => !f.isFolder).toList();
  }

  static Future<Uint8List?> downloadFile(String fileId) async {
    final token = await AuthService.getDriveToken();
    if (token == null) return null;

    final res = await http.get(
      Uri.parse('$_baseUrl/files/$fileId?alt=media'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode != 200) return null;
    return res.bodyBytes;
  }
}
