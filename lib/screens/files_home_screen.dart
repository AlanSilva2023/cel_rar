import 'package:flutter/material.dart';
import 'package:cel_rar/screens/local_files_screen.dart';
import 'package:cel_rar/screens/cloud_files_screen.dart';

class FilesHomeScreen extends StatefulWidget {
  const FilesHomeScreen({super.key});

  @override
  State<FilesHomeScreen> createState() => _FilesHomeScreenState();
}

class _FilesHomeScreenState extends State<FilesHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const LocalFilesScreen(),
    const CloudFilesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            selectedIcon: Icon(Icons.folder),
            label: 'Arquivos',
          ),
          NavigationDestination(
            icon: Icon(Icons.cloud_outlined),
            selectedIcon: Icon(Icons.cloud),
            label: 'Nuvem',
          ),
        ],
      ),
    );
  }
}
