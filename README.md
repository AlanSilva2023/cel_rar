# cel_rar

Aplicativo Flutter para **compactar e descompactar arquivos locais (ZIP)** com o diferencial de **pesquisar arquivos no Google Drive, Dropbox e OneDrive**.

## Funcionalidades

- 📦 Compactar arquivos locais em ZIP
- 📂 Descompactar ZIP para o armazenamento do app
- ☁️ Buscar arquivos por nome no Google Drive, Dropbox e OneDrive (busca unificada)
- ⬇️ Baixar arquivos encontrados na nuvem para o dispositivo local
- 🔐 Autenticação OAuth via Google Sign-In e armazenamento seguro de tokens

## Estrutura

```
lib/
  main.dart              # ponto de entrada
  screens/
    home_screen.dart             # tela inicial
    compression_screen.dart      # compactar/descompactar local
    cloud_search_screen.dart     # busca na nuvem
  services/
    compression_service.dart     # ZIP via pacote archive
    auth_service.dart            # tokens OAuth + Google Sign-In
    drive_service.dart           # Google Drive API v3 (REST)
    dropbox_service.dart         # Dropbox API v2 (REST)
    onedrive_service.dart        # Microsoft Graph API (REST)
    cloud_search_service.dart    # busca agregada nos 3 provedores
  models/
    cloud_file.dart              # modelo unificado de arquivo
```

## Como executar

```bash
flutter pub get
flutter run
```

## Dependências principais

- `archive` — compactação/descompactação ZIP
- `file_picker` / `path_provider` — seletor e caminhos locais
- `http` — chamadas REST para Drive, Dropbox e OneDrive
- `google_sign_in` / `flutter_secure_storage` — autenticação e tokens

## Licença

Livre para uso.
