import 'package:flutter/material.dart';
import '../models/cloud_file.dart';
import '../services/cloud_search_service.dart';
import '../services/auth_service.dart';
import '../services/drive_service.dart';
import '../services/dropbox_service.dart';
import '../services/onedrive_service.dart';
import '../services/compression_service.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class CloudFilesScreen extends StatefulWidget {
  const CloudFilesScreen({super.key});

  @override
  State<CloudFilesScreen> createState() => _CloudFilesScreenState();
}

class _CloudFilesScreenState extends State<CloudFilesScreen> {
  final List<CloudFile> _results = [];
  bool _isLoading = false;
  String _query = '';
  String _status = 'Não conectado';

  @override
  void initState() {
    super.initState();
    _checkConnection();
  }

  Future<void> _checkConnection() async {
    final token = await AuthService.getDriveToken();
    if (!mounted) return;
    setState(() => _status = token != null ? 'Conectado ao Drive' : 'Não conectado');
  }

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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro na busca: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _loginDrive() async {
    final account = await AuthService.signInGoogleWithDriveToken();
    if (!mounted) return;
    if (account != null) {
      setState(() => _status = 'Conectado: ${account.displayName ?? account.email}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Conectado ao Google Drive'), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login cancelado ou falhou'), backgroundColor: Colors.orange),
      );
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
      if (bytes == null) throw Exception('Não foi possível baixar');

      final dir = await getApplicationDocumentsDirectory();
      final outFile = File('${dir.path}/${file.name}');
      await outFile.writeAsBytes(bytes!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Baixado: ${file.name}'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao baixar: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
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
      appBar: AppBar(
        title: Text(_status),
        actions: [
          IconButton(
            icon: const Icon(Icons.login),
            onPressed: _loginDrive,
            tooltip: 'Conectar Google Drive',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscar arquivos na nuvem...',
                prefixIcon: const Icon(Icons.search),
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
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.cloud_off, size: 64, color: Colors.grey),
                            const SizedBox(height: 12),
                            Text(
                              'Digite um nome e busque nos provedores conectados.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _results.length,
                        itemBuilder: (_, i) {
                          final f = _results[i];
                          return ListTile(
                            leading: _providerBadge(f.provider),
                            title: Text(f.name),
                            subtitle: Text('${f.displaySize}  •  ${f.provider}'),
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
