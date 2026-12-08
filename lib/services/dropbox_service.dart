import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cloud_file.dart';
import 'auth_service.dart';

/// Serviço do Dropbox (API v2) com listagem por pasta.
class DropboxService {
  static const _baseUrl = 'https://api.dropboxapi.com/2';
  static const _contentUrl = 'https://content.dropboxapi.com/2';

  static Future<bool> isConnected() async {
    final token = await AuthService.getDropboxToken();
    return token != null;
  }

  static Future<List<CloudFile>> listFolder({String? path}) async {
    final token = await AuthService.getDropboxToken();
    if (token == null) return [];

    final res = await http.post(
      Uri.parse('$_baseUrl/files/list_folder'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'path': path ?? '',
        'recursive': false,
        'include_deleted': false,
        'include_mounted_folders': true,
        'include_non_downloadable_files': true,
        'limit': 1000,
      }),
    );

    if (res.statusCode != 200) return [];

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final entries = data['entries'] as List? ?? [];

    return entries.map((e) {
      return CloudFile(
        id: e['id'] ?? e['path_lower'] ?? '',
        name: e['name'] ?? '',
        mimeType: e['.tag'] == 'file' ? 'application/octet-stream' : 'folder',
        size: (e['size'] ?? 0) as int,
        provider: 'dropbox',
        webViewLink: 'https://www.dropbox.com/home',
        parentId: path,
        pathLower: e['path_lower'],
      );
    }).toList();
  }

  static Future<List<CloudFile>> searchFiles(String query) async {
    final token = await AuthService.getDropboxToken();
    if (token == null) return [];

    final res = await http.post(
      Uri.parse('$_baseUrl/files/search_v2'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'query': query,
        'max_results': 50,
      }),
    );

    if (res.statusCode != 200) return [];

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final matches = data['matches'] as List? ?? [];

    return matches.map((m) {
      final md = m['metadata'] as Map<String, dynamic>;
      final entry = md['metadata'] as Map<String, dynamic>;
      return CloudFile(
        id: entry['id'] ?? '',
        name: entry['name'] ?? '',
        mimeType: entry['.tag'] == 'file' ? 'application/octet-stream' : 'folder',
        size: (entry['size'] ?? 0) as int,
        provider: 'dropbox',
        webViewLink: 'https://www.dropbox.com/home',
        pathLower: entry['path_lower'],
      );
    }).toList();
  }

  /// Faz download de um arquivo do Dropbox.
  static Future<List<int>?> downloadFile(String fileId) async {
    final token = await AuthService.getDropboxToken();
    if (token == null) return null;

    final res = await http.post(
      Uri.parse('$_contentUrl/files/download'),
      headers: {
        'Authorization': 'Bearer $token',
        'Dropbox-API-Arg': jsonEncode({'path': fileId}),
      },
    );

    if (res.statusCode != 200) return null;
    return res.bodyBytes;
  }
}
