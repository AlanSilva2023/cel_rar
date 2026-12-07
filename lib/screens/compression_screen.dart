import 'dart:io';
import 'package:flutter/material.dart';
import '../services/compression_service.dart';

class CompressionScreen extends StatefulWidget {
  const CompressionScreen({super.key});

  @override
  State<CompressionScreen> createState() => _CompressionScreenState();
}

class _CompressionScreenState extends State<CompressionScreen> {
  final Set<String> _selectedPaths = {};
  List<FileSystemEntity> _allFiles = [];
  bool _isProcessing = false;
  String _status = 'Nenhum arquivo selecionado';
  final TextEditingController _zipNameController = TextEditingController(text: 'arquivo');

  @override
  void initState() {
    super.initState();
    _refreshFiles();
  }

  Future<void> _refreshFiles() async {
    final files = await CompressionService.listDirectoryFiles();
    if (!mounted) return;
    setState(() => _allFiles = files);
  }

  void _toggleFile(String path) {
    setState(() {
      if (_selectedPaths.contains(path)) {
        _selectedPaths.remove(path);
      } else {
        _selectedPaths.add(path);
      }
      _status = '${_selectedPaths.length} arquivo(s) selecionado(s)';
    });
  }

  Future<void> _zip() async {
    if (_selectedPaths.isEmpty) return;
    setState(() => _isProcessing = true);

    try {
      final files = _selectedPaths.map((p) => File(p)).toList();
      final zipName = _zipNameController.text.isEmpty
          ? 'arquivo'
          : _zipNameController.text;
      await CompressionService.zipFiles(files, zipName);
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _selectedPaths.clear();
        _status = 'ZIP criado: $zipName.zip';
      });
      _refreshFiles();
      _showResult('Sucesso', 'Arquivo compactado salvo em:\n$zipName.zip');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      _showError('Erro ao compactar: $e');
    }
  }

  Future<void> _unzip(String zipPath) async {
    setState(() => _isProcessing = true);
    try {
      final dir = await CompressionService.unzip(File(zipPath));
      if (!mounted) return;
      setState(() => _isProcessing = false);
      _refreshFiles();
      _showResult('Sucesso', 'Arquivos extraídos para:\n${dir.path}');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      _showError('Erro ao descompactar: $e');
    }
  }

  void _showResult(String title, String body) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final zipFiles = _allFiles.whereType<File>().where((f) => f.path.endsWith('.zip')).toList();
    final otherFiles = _allFiles.whereType<File>().where((f) => !f.path.endsWith('.zip')).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Compactar / Descompactar')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Arquivos no diretório do app:\n'
              'Selecione para compactar ou toque em um ZIP para extrair.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 12),
            // Nome do ZIP de saída
            Row(
              children: [
                const SizedBox(width: 60, child: Text('Nome ZIP:')),
                Expanded(
                  child: TextField(
                    controller: _zipNameController,
                    decoration: const InputDecoration(
                      hintText: 'arquivo',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Arquivos selecionáveis (não ZIP)
            if (otherFiles.isNotEmpty) ...[
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('Arquivos para compactar:', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 200,
                child: ListView.builder(
                  itemCount: otherFiles.length,
                  itemBuilder: (_, i) {
                    final f = otherFiles[i];
                    final isSelected = _selectedPaths.contains(f.path);
                    return CheckboxListTile(
                      title: Text(f.path.split('/').last),
                      subtitle: Text('${f.lengthSync()} bytes'),
                      value: isSelected,
                      onChanged: (_) => _toggleFile(f.path),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    );
                  },
                ),
              ),
            ] else
              const Text('Nenhum arquivo local disponível para compactar.', style: TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isProcessing || _selectedPaths.isEmpty ? null : _zip,
                icon: const Icon(Icons.add),
                label: const Text('Criar ZIP'),
              ),
            ),
            const Divider(height: 32),
            // ZIPs disponíveis para extrair
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('ZIPs para extrair:', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            if (zipFiles.isNotEmpty)
              SizedBox(
                height: 150,
                child: ListView.builder(
                  itemCount: zipFiles.length,
                  itemBuilder: (_, i) {
                    final f = zipFiles[i];
                    return ListTile(
                      title: Text(f.path.split('/').last),
                      subtitle: Text('${f.lengthSync()} bytes'),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => _unzip(f.path),
                    );
                  },
                ),
              )
            else
              const Text('Nenhum ZIP disponível.', style: TextStyle(fontSize: 13, color: Colors.grey)),
            if (_isProcessing) ...[
              const SizedBox(height: 24),
              const CircularProgressIndicator(),
            ],
          ],
        ),
      ),
    );
  }
}
