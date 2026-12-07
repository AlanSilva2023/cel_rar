import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/compression_service.dart';

class CompressionScreen extends StatefulWidget {
  const CompressionScreen({super.key});

  @override
  State<CompressionScreen> createState() => _CompressionScreenState();
}

class _CompressionScreenState extends State<CompressionScreen> {
  final List<File> _selectedFiles = [];
  bool _isProcessing = false;
  String _status = 'Nenhum arquivo selecionado';

  Future<void> _pickFiles() async {
    final files = await CompressionService.pickFiles(allowMultiple: true);
    if (!mounted) return;
    setState(() {
      _selectedFiles
        ..clear()
        ..addAll(files);
      _status = '${files.length} arquivo(s) selecionado(s)';
    });
  }

  Future<void> _zip() async {
    if (_selectedFiles.isEmpty) return;
    setState(() => _isProcessing = true);

    final savePath = await CompressionService.saveZip();
    if (savePath == null) {
      setState(() => _isProcessing = false);
      return;
    }

    try {
      final suggested = savePath.split('/').last.replaceAll('.zip', '');
      await CompressionService.zipFiles(_selectedFiles, suggested);
      if (!mounted) return;
      setState(() {
        _isProcessing = false;
        _status = 'ZIP criado em: $savePath';
      });
      _showResult('Sucesso', 'Arquivo compactado salvo em:\n$savePath');
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      _showError('Erro ao compactar: $e');
    }
  }

  Future<void> _unzip() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowedExtensions: ['zip'],
    );
    if (result == null || result.paths.first == null) return;

    setState(() => _isProcessing = true);
    try {
      final dir = await CompressionService.unzip(File(result.paths.first!));
      if (!mounted) return;
      setState(() => _isProcessing = false);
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
    return Scaffold(
      appBar: AppBar(title: const Text('Compactar / Descompactar')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Escolha arquivos locais para criar um ZIP,\n'
              'ou selecione um ZIP para extrair.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isProcessing ? null : _pickFiles,
                icon: const Icon(Icons.folder_open),
                label: const Text('Selecionar arquivos'),
              ),
            ),
            const SizedBox(height: 12),
            Text(_status,
                style: TextStyle(
                    fontSize: 14, color: Colors.grey, fontStyle: FontStyle.italic)),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isProcessing || _selectedFiles.isEmpty ? null : _zip,
                icon: const Icon(Icons.add),
                label: const Text('Criar ZIP'),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isProcessing ? null : _unzip,
                icon: const Icon(Icons.unarchive),
                label: const Text('Descompactar ZIP'),
              ),
            ),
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
