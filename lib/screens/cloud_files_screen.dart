import 'package:flutter/material.dart';
import '../models/cloud_file.dart';
import '../services/auth_service.dart';
import '../services/cloud_search_service.dart';
import '../services/drive_service.dart';
import '../services/dropbox_service.dart';
import '../services/onedrive_service.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

/// Tela principal da nuvem: mostra apenas as contas conectadas.
class CloudFilesScreen extends StatefulWidget {
  const CloudFilesScreen({super.key});

  @override
  State<CloudFilesScreen> createState() => _CloudFilesScreenState();
}

class _CloudFilesScreenState extends State<CloudFilesScreen> {
  final List<Map<String, dynamic>> _accounts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    final accounts = <Map<String, dynamic>>[];

    if (await DriveService.isConnected()) {
      accounts.add({
        'provider': 'drive',
        'name': 'Google Drive',
        'icon': Icons.drive_file_rename_outline,
        'color': const Color(0xFF4285F4),
      });
    }
    if (await DropboxService.isConnected()) {
      accounts.add({
        'provider': 'dropbox',
        'name': 'Dropbox',
        'icon': Icons.cloud,
        'color': const Color(0xFF007EE5),
      });
    }
    if (await OneDriveService.isConnected()) {
      accounts.add({
        'provider': 'onedrive',
        'name': 'OneDrive',
        'icon': Icons.cloud,
        'color': const Color(0xFF0078D4),
      });
    }

    if (!mounted) return;
    setState(() {
      _accounts.clear();
      _accounts.addAll(accounts);
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nuvem'),
        actions: [
          IconButton(
            icon: const Icon(Icons.login),
            onPressed: _loginDrive,
            tooltip: 'Conectar Google Drive',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _accounts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_off, size: 80, color: Colors.grey),
                      const SizedBox(height: 16),
                      Text(
                        'Nenhuma conta conectada',
                        style: TextStyle(fontSize: 18, color: Colors.grey.shade700),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Toque em "Conectar Google Drive" para começar.',
                        style: TextStyle(color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _loginDrive,
                        icon: const Icon(Icons.login),
                        label: const Text('Conectar Google Drive'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: _accounts.length,
                  itemBuilder: (_, i) {
                    final acc = _accounts[i];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: acc['color'].withValues(alpha: 0.15),
                        child: Icon(acc['icon'], color: acc['color']),
                      ),
                      title: Text(acc['name']),
                      subtitle: const Text('Toque para abrir pastas e arquivos'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CloudFolderScreen(
                              provider: acc['provider'],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }

  Future<void> _loginDrive() async {
    final account = await AuthService.signInGoogleWithDriveToken();
    if (!mounted) return;
    if (account != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Conectado ao Google Drive'),
            backgroundColor: Colors.green),
      );
      _loadAccounts();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Login cancelado ou falhou'),
            backgroundColor: Colors.orange),
      );
    }
  }
}

/// Tela de navegação por pastas dentro de um provedor de nuvem.
class CloudFolderScreen extends StatefulWidget {
  final String provider; // 'drive', 'dropbox', 'onedrive'

  const CloudFolderScreen({super.key, required this.provider});

  @override
  State<CloudFolderScreen> createState() => _CloudFolderScreenState();
}

class _CloudFolderScreenState extends State<CloudFolderScreen> {
  final List<CloudFile> _items = [];
  final List<String> _breadcrumbs = ['Raiz'];
  final List<String?> _folderIds = [null]; // parentId/pathLower/itemId por nível
  bool _isLoading = false;

  String get _providerName {
    switch (widget.provider) {
      case 'drive':
        return 'Google Drive';
      case 'dropbox':
        return 'Dropbox';
      case 'onedrive':
        return 'OneDrive';
      default:
        return widget.provider;
    }
  }

  Color get _providerColor {
    switch (widget.provider) {
      case 'drive':
        return const Color(0xFF4285F4);
      case 'dropbox':
        return const Color(0xFF007EE5);
      case 'onedrive':
        return const Color(0xFF0078D4);
      default:
        return Colors.grey;
    }
  }

  IconData get _providerIcon {
    switch (widget.provider) {
      case 'drive':
        return Icons.drive_file_rename_outline;
      case 'dropbox':
        return Icons.cloud;
      case 'onedrive':
        return Icons.cloud;
      default:
        return Icons.cloud;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadFolder(null);
  }

  Future<void> _loadFolder(String? parentId) async {
    setState(() => _isLoading = true);
    try {
      List<CloudFile> files;
      switch (widget.provider) {
        case 'drive':
          files = await CloudSearchService.listDriveFolder(parentId);
          break;
        case 'dropbox':
          files = await CloudSearchService.listDropboxFolder(parentId);
          break;
        case 'onedrive':
          files = await CloudSearchService.listOneDriveFolder(parentId);
          break;
        default:
          files = [];
      }
      if (!mounted) return;
      setState(() {
        _items.clear();
        _items.addAll(files);
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao abrir pasta: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _enterFolder(CloudFile folder) {
    setState(() {
      _breadcrumbs.add(folder.name);
      _folderIds.add(folder.id);
    });
    _loadFolder(folder.id);
  }

  void _goBack() {
    if (_folderIds.length > 1) {
      setState(() {
        _breadcrumbs.removeLast();
        _folderIds.removeLast();
      });
      _loadFolder(_folderIds.last);
    }
  }

  Future<void> _download(CloudFile file) async {
    setState(() => _isLoading = true);
    try {
      List<int>? bytes;
      switch (widget.provider) {
        case 'drive':
          bytes = await DriveService.downloadFile(file.id);
          break;
        case 'dropbox':
          bytes = await DropboxService.downloadFile(file.id);
          break;
        case 'onedrive':
          bytes = await OneDriveService.downloadFile(file.id);
          break;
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

  Widget _itemIcon(CloudFile file) {
    if (file.isFolder) {
      return Icon(Icons.folder, color: Colors.brown);
    }
    final ext = file.name.toLowerCase();
    if (ext.endsWith('.zip')) return Icon(Icons.folder_zip, color: Colors.deepPurple);
    if (ext.endsWith('.pdf')) return Icon(Icons.picture_as_pdf, color: Colors.red);
    if (ext.endsWith('.jpg') || ext.endsWith('.jpeg') || ext.endsWith('.png')) {
      return Icon(Icons.image, color: Colors.green);
    }
    if (ext.endsWith('.mp3') || ext.endsWith('.wav')) {
      return Icon(Icons.music_note, color: Colors.orange);
    }
    if (ext.endsWith('.mp4')) return Icon(Icons.video_library, color: Colors.blue);
    return Icon(Icons.insert_drive_file, color: Colors.grey);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_providerName),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Icon(_providerIcon, color: _providerColor),
        ],
      ),
      body: Column(
        children: [
          // Breadcrumbs
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _breadcrumbs.length,
              itemBuilder: (_, i) {
                final isLast = i == _breadcrumbs.length - 1;
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (i > 0)
                      const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                    GestureDetector(
                      onTap: isLast
                          ? null
                          : () {
                              setState(() {
                                _breadcrumbs.removeRange(i + 1, _breadcrumbs.length);
                                _folderIds.removeRange(i + 1, _folderIds.length);
                              });
                              _loadFolder(_folderIds.last);
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          _breadcrumbs[i],
                          style: TextStyle(
                            color: isLast ? _providerColor : Colors.grey,
                            fontWeight:
                                isLast ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const Divider(height: 1),
          // Conteúdo
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? const Center(child: Text('Pasta vazia'))
                    : ListView.builder(
                        itemCount: _items.length,
                        itemBuilder: (_, i) {
                          final f = _items[i];
                          return ListTile(
                            leading: _itemIcon(f),
                            title: Text(f.name),
                            subtitle: Text(
                              f.isFolder ? 'Pasta' : '${f.displaySize}',
                            ),
                            trailing: f.isFolder
                                ? const Icon(Icons.chevron_right)
                                : IconButton(
                                    icon: const Icon(Icons.download),
                                    onPressed: () => _download(f),
                                  ),
                            onTap: f.isFolder ? () => _enterFolder(f) : null,
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
