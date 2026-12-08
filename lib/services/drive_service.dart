import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../models/cloud_file.dart';
import 'auth_service.dart';

/// Serviço do Google Drive (API REST v3) com listagem por pasta.
class DriveService {
  static const _baseUrl = 'https://www.googleapis.com/drive/v3';

  static Future<bool> isConnected() async {
    final token = await AuthService.getDriveToken();
    return token != null;
  }

  static Future<List<CloudFile>> listFolder({String? parentId, int pageSize = 50}) async {
    final token = await AuthService.getDriveToken();
    if (token == null) return [];

    final q = parentId == null
        ? "'root' in parents and trashed = false"
        : "'$parentId' in parents and trashed = false";

    final encoded = Uri.encodeComponent(q);
    final res = await http.get(
      Uri.parse(
          '$_baseUrl/files?q=$encoded&pageSize=$pageSize&fields=files(id,name,mimeType,size,webViewLink,modifiedTime),nextPageToken'),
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
        parentId: parentId,
      );
    }).toList();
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
    }).toList();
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
