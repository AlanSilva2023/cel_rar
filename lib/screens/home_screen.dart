import 'package:flutter/material.dart';
import 'compression_screen.dart';
import 'cloud_search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('cel_rar'),
        centerTitle: true,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.archive, size: 80, color: Colors.deepPurple),
            const SizedBox(height: 24),
            Text(
              'Compacte e descompacte arquivos locais\n'
              'e busque arquivos na nuvem.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 40),
            _button(context, 'Compactar / Descompactar', Icons.archive, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CompressionScreen()),
              );
            }),
            const SizedBox(height: 16),
            _button(context, 'Buscar na nuvem (Drive / Dropbox / OneDrive)',
                Icons.cloud, () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CloudSearchScreen()),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _button(BuildContext context, String label, IconData icon,
      VoidCallback onTap) {
    return SizedBox(
      width: 320,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon),
        label: Text(label, style: const TextStyle(fontSize: 16)),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }
}
