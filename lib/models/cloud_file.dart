/// Modelo unificado de arquivo (local ou na nuvem).
class CloudFile {
  final String id;
  final String name;
  final String? mimeType;
  final int size;
  final String provider; // 'local', 'drive', 'dropbox', 'onedrive'
  final String? webViewLink; // link para abrir no navegador (nuvem)
  final String? path; // caminho local (arquivo local)
  final String? parentId; // ID da pasta pai (nuvem)
  final String? pathLower; // caminho minúsculo (dropbox)
  final DateTime? modifiedTime;

  CloudFile({
    required this.id,
    required this.name,
    this.mimeType,
    required this.size,
    required this.provider,
    this.webViewLink,
    this.path,
    this.parentId,
    this.pathLower,
    this.modifiedTime,
  });

  factory CloudFile.fromJson(Map<String, dynamic> json, String provider) {
    return CloudFile(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      mimeType: json['mimeType'],
      size: (json['size'] ?? 0) as int,
      provider: provider,
      webViewLink: json['webViewLink'],
      modifiedTime: json['modifiedTime'] != null
          ? DateTime.tryParse(json['modifiedTime'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'mimeType': mimeType,
        'size': size,
        'provider': provider,
        'webViewLink': webViewLink,
        'path': path,
        'modifiedTime': modifiedTime?.toIso8601String(),
      };

  String get displaySize {
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    if (size < 1024 * 1024 * 1024) {
      return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(size / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  bool get isFolder => mimeType == 'folder' ||
      mimeType == 'application/vnd.google-apps.folder';
}
