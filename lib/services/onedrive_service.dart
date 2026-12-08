import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/cloud_file.dart';
import 'auth_service.dart';

/// Serviço do OneDrive (Microsoft Graph API) com listagem por pasta.
class OneDriveService {
  static const _graphUrl = 'https://graph.microsoft.com/v1.0';

  static Future<bool> isConnected() async {
    final token = await AuthService.getOneDriveToken();
    return token != null;
  }

  static Future<List<CloudFile>> listFolder({String? itemId}) async {
    final token = await AuthService.getOneDriveToken();
    if (token == null) return [];

    final path = itemId == null
        ? '/me/drive/root/children'
        : '/me/drive/items/$itemId/children';

    final res = await http.get(
      Uri.parse('$_graphUrl$path'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode != 200) return [];

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final items = data['value'] as List? ?? [];

    return items.map((e) {
      return CloudFile(
        id: e['id'] ?? '',
        name: e['name'] ?? '',
        mimeType: e['file'] != null ? e['file']['mimeType'] : 'folder',
        size: (e['size'] ?? 0) as int,
        provider: 'onedrive',
        webViewLink: e['webUrl'],
        parentId: itemId,
      );
    }).toList();
  }

  static Future<List<CloudFile>> searchFiles(String query) async {
    final token = await AuthService.getOneDriveToken();
    if (token == null) return [];

    return _listItems('/me/drive/root/children', token).then((items) {
      return items.where((f) => f.name.toLowerCase().contains(query.toLowerCase())).toList();
    });
  }

  static Future<List<CloudFile>> _listItems(String path, String token) async {
    final res = await http.get(
      Uri.parse('$_graphUrl$path'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode != 200) return [];

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final items = data['value'] as List? ?? [];

    return items.map((e) {
      return CloudFile(
        id: e['id'] ?? '',
        name: e['name'] ?? '',
        mimeType: e['file'] != null ? e['file']['mimeType'] : 'folder',
        size: (e['size'] ?? 0) as int,
        provider: 'onedrive',
        webViewLink: e['webUrl'],
      );
    }).toList();
  }

  /// Faz download de um arquivo do OneDrive.
  static Future<List<int>?> downloadFile(String fileId) async {
    final token = await AuthService.getOneDriveToken();
    if (token == null) return null;

    final res = await http.get(
      Uri.parse('$_graphUrl/me/drive/items/$fileId/content'),
      headers: {'Authorization': 'Bearer $token'},
    );

    if (res.statusCode != 200) return null;
    return res.bodyBytes;
  }
}
