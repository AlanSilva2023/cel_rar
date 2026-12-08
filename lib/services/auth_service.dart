import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Armazena e recupera tokens de acesso OAuth dos provedores de nuvem.
class AuthService {
  static const _storage = FlutterSecureStorage();

  static const _kDriveToken = 'drive_access_token';
  static const _kDropboxToken = 'dropbox_access_token';
  static const _kOneDriveToken = 'onedrive_access_token';

  // ---------- Google Drive ----------
  static Future<void> saveDriveToken(String token) async {
    await _storage.write(key: _kDriveToken, value: token);
  }

  static Future<bool> isDriveConnected() async {
    final token = await getDriveToken();
    return token != null;
  }

  static Future<String?> getDriveToken() async =>
      _storage.read(key: _kDriveToken);

  static Future<void> deleteDriveToken() async =>
      _storage.delete(key: _kDriveToken);

  // ---------- Dropbox ----------
  static Future<void> saveDropboxToken(String token) async {
    await _storage.write(key: _kDropboxToken, value: token);
  }

  static Future<bool> isDropboxConnected() async {
    final token = await getDropboxToken();
    return token != null;
  }

  static Future<String?> getDropboxToken() async =>
      _storage.read(key: _kDropboxToken);

  static Future<void> deleteDropboxToken() async =>
      _storage.delete(key: _kDropboxToken);

  // ---------- OneDrive ----------
  static Future<void> saveOneDriveToken(String token) async {
    await _storage.write(key: _kOneDriveToken, value: token);
  }

  static Future<bool> isOneDriveConnected() async {
    final token = await getOneDriveToken();
    return token != null;
  }

  static Future<String?> getOneDriveToken() async =>
      _storage.read(key: _kOneDriveToken);

  static Future<void> deleteOneDriveToken() async =>
      _storage.delete(key: _kOneDriveToken);

  // ---------- Google Sign-In helper ----------
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: [
      'https://www.googleapis.com/auth/drive.readonly',
      'https://www.googleapis.com/auth/drive.file',
    ],
  );

  static Future<GoogleSignInAccount?> signInGoogle() async {
    return await _googleSignIn.signIn();
  }

  /// Faz login no Google e salva o token de acesso do Drive no armazenamento seguro.
  static Future<GoogleSignInAccount?> signInGoogleWithDriveToken() async {
    final account = await _googleSignIn.signIn();
    if (account == null) return null;

    final auth = await account.authentication;
    final token = auth.accessToken;
    if (token != null) await saveDriveToken(token);
    return account;
  }

  static Future<void> signOutGoogle() async =>
      _googleSignIn.signOut();
}
