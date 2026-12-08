import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/cloud_file.dart';
import '../services/auth_service.dart';
import '../services/cloud_search_service.dart';
import '../services/drive_service.dart';
import '../services/dropbox_service.dart';
import '../services/onedrive_service.dart';

class CloudSearchScreen extends StatefulWidget {
  const CloudSearchScreen({super.key});

  @override
  State<CloudSearchScreen> createState() => _CloudSearchScreenState();
}

class _CloudSearchScreenState extends State<CloudSearchScreen> {
  final List<CloudFile> _results = [];
  bool _isLoading = false;
  String _query = '';

  Future<void> _search() async {
    if (_query.trim().isEmpty) return;
    setState(() {
      _isLoading = true;
      _results.clear();
    });

    try {
      final files = await CloudSearchService.searchAll(_query);
      if (!mounted) return;
      setState(() {
        _results.addAll(files);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack('Erro na busca: $e', Colors.red);
    }
  }

  Future<void> _download(CloudFile file) async {
    setState(() => _isLoading = true);

    try {
      List<int>? bytes;

      if (file.provider == 'drive') {
        bytes = await DriveService.downloadFile(file.id);
      } else if (file.provider == 'dropbox') {
        bytes = await DropboxService.downloadFile(file.id);
      } else if (file.provider == 'onedrive') {
        bytes = await OneDriveService.downloadFile(file.id);
      }

      if (bytes == null) {
        if (!mounted) return;
        _showSnack('Não foi possível baixar o arquivo', Colors.red);
        return;
      }

      final dir = await getApplicationDocumentsDirectory();
      final outFile = File('${dir.path}/${file.name}');
      await outFile.writeAsBytes(bytes);

      if (!mounted) return;
      _showSnack('Baixado: ${outFile.path}', Colors.green);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showSnack('Erro ao baixar: $e', Colors.red);
    }
  }

  void _showSnack(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  Widget _providerBadge(String provider) {
    Color color;
    IconData icon;
    switch (provider) {
      case 'drive':
        color = const Color(0xFF4285F4);
        icon = Icons.drive_file_rename_outline;
        break;
      case 'dropbox':
        color = const Color(0xFF007EE5);
        icon = Icons.cloud;
        break;
      case 'onedrive':
        color = const Color(0xFF0078D4);
        icon = Icons.cloud;
        break;
      default:
        color = Colors.grey;
        icon = Icons.cloud;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(provider.toUpperCase(),
              style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar na nuvem')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Nome do arquivo...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.login, color: Colors.deepPurple),
                  onPressed: () async {
                    final account = await AuthService.signInGoogleWithDriveToken();
                    if (!mounted) return;
                    if (account != null) {
                      _showSnack(
                          'Conectado ao Google Drive: ${account.displayName}', Colors.green);
                    } else {
                      _showSnack(
                          'Login cancelado ou falhou.', Colors.orange);
                    }
                  },
                ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (v) => _query = v,
              onSubmitted: (_) => _search(),
            ),
          ),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _search,
              icon: const Icon(Icons.search),
              label: const Text('Buscar em todos os provedores'),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _results.isEmpty
                    ? const Center(
                        child: Text(
                            'Digite um nome e busque nos provedores conectados.'))
                    : ListView.builder(
                        itemCount: _results.length,
                        itemBuilder: (_, i) {
                          final f = _results[i];
                          return ListTile(
                            leading: _providerBadge(f.provider),
                            title: Text(f.name),
                            subtitle:
                                Text('${f.displaySize}  •  ${f.provider}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.download),
                              onPressed: () => _download(f),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
