import 'dart:io';
import 'package:flutter/material.dart';
import '../services/compression_service.dart';

class LocalFilesScreen extends StatefulWidget {
  const LocalFilesScreen({super.key});

  @override
  State<LocalFilesScreen> createState() => _LocalFilesScreenState();
}

class _LocalFilesScreenState extends State<LocalFilesScreen> {
  Directory _currentDir = Directory('/storage/emulated/0');
  final List<String> _breadcrumbs = ['Arquivos'];
  bool _isLoading = false;

  List<FileSystemEntity> _items = [];

  @override
  void initState() {
    super.initState();
    _loadDir();
  }

  Future<void> _loadDir() async {
    setState(() => _isLoading = true);
    try {
      if (!await _currentDir.exists()) {
        _currentDir = Directory('/storage/emulated/0');
      }
      final entities = _currentDir.listSync()
        ..sort((a, b) {
          if (a is Directory && b is File) return -1;
          if (a is File && b is Directory) return 1;
          return a.path.toLowerCase().compareTo(b.path.toLowerCase());
        });
      if (!mounted) return;
      setState(() {
        _items = entities;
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

  void _enterDir(Directory dir) {
    setState(() {
      _currentDir = dir;
      _breadcrumbs.add(dir.path.split('/').last);
    });
    _loadDir();
  }

  void _goBack() {
    if (_currentDir.parent != null && _breadcrumbs.length > 1) {
      setState(() {
        _currentDir = _currentDir.parent!;
        _breadcrumbs.removeLast();
      });
      _loadDir();
    }
  }

  IconData _iconData(FileSystemEntity entity) {
    if (entity is Directory) return Icons.folder;
    final ext = entity.path.toLowerCase();
    if (ext.endsWith('.zip')) return Icons.folder_zip;
    if (ext.endsWith('.pdf')) return Icons.picture_as_pdf;
    if (ext.endsWith('.jpg') || ext.endsWith('.jpeg') || ext.endsWith('.png')) return Icons.image;
    if (ext.endsWith('.mp3') || ext.endsWith('.wav')) return Icons.music_note;
    if (ext.endsWith('.mp4')) return Icons.video_library;
    if (ext.endsWith('.doc') || ext.endsWith('.docx')) return Icons.description;
    if (ext.endsWith('.xls') || ext.endsWith('.xlsx')) return Icons.table_view;
    if (ext.endsWith('.txt')) return Icons.article;
    return Icons.insert_drive_file;
  }

  Color _iconColor(IconData name) {
    switch (name) {
      case Icons.folder: return Colors.brown;
      case Icons.folder_zip: return Colors.deepPurple;
      case Icons.picture_as_pdf: return Colors.red;
      case Icons.image: return Colors.green;
      case Icons.music_note: return Colors.orange;
      case Icons.video_library: return Colors.blue;
      case Icons.description: return Colors.blue;
      case Icons.table_view: return Colors.green;
      case Icons.article: return Colors.grey;
      default: return Colors.grey;
    }
  }

  Future<void> _zipSelected(List<File> files) async {
    final nameCtrl = TextEditingController(text: 'arquivo');
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Criar ZIP'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(hintText: 'Nome do arquivo'),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, nameCtrl.text),
            child: const Text('Criar'),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) return;

    setState(() => _isLoading = true);
    try {
      await CompressionService.zipFiles(files, result);
      if (!mounted) return;
      _loadDir();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ZIP criado: $result.zip'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao compactar: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _unzip(File zipFile) async {
    setState(() => _isLoading = true);
    try {
      await CompressionService.unzip(zipFile);
      if (!mounted) return;
      _loadDir();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Extraído: ${zipFile.path.split('/').last}'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro ao extrair: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Arquivos'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _goBack,
        ),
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
                    if (i > 0) const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                    GestureDetector(
                      onTap: isLast ? null : () {
                        // navegar para pasta anterior
                        final dir = Directory('/storage/emulated/0/${_breadcrumbs.sublist(1, i + 1).join('/')}');
                        _currentDir = dir;
                        _breadcrumbs.removeRange(i + 1, _breadcrumbs.length);
                        _loadDir();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          _breadcrumbs[i],
                          style: TextStyle(
                            color: isLast ? Colors.deepPurple : Colors.grey,
                            fontWeight: isLast ? FontWeight.bold : FontWeight.normal,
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
                          final item = _items[i];
                          final isDir = item is Directory;
                          final name = item.path.split('/').last;
                          return ListTile(
                            leading: Icon(_iconData(item), color: _iconColor(_iconData(item))),
                            title: Text(name),
                            subtitle: isDir
                                ? const Text('Pasta')
                                : Text('${(item as File).lengthSync()} bytes'),
                            trailing: isDir
                                ? const Icon(Icons.chevron_right)
                                : (name.toLowerCase().endsWith('.zip')
                                    ? IconButton(
                                        icon: const Icon(Icons.unarchive),
                                        onPressed: () => _unzip(item as File),
                                      )
                                    : null),
                            onTap: isDir
                                ? () => _enterDir(item as Directory)
                                : null,
                            onLongPress: !isDir
                                ? () => _zipSelected([item as File])
                                : null,
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final files = _items.whereType<File>().toList();
          if (files.isEmpty) return;
          _zipSelected(files);
        },
        icon: const Icon(Icons.add),
        label: const Text('Compactar'),
      ),
    );
  }
}
