import 'package:app/core/storage/secure_token_storage.dart';

class TokenStorageService {

  static final SecureTokenStorage _storage = SecureTokenStorage(); 

  /// Save session token across any platform
  Future<void> saveToken(String token) async {
    await _storage.saveSessionToken(token);
  }

  /// Retrieve session token across any platform
  Future<String?> getToken() async {
    return await _storage.getSessionToken();
  }

  /// Delete session token on logout
  Future<void> clearToken() async {
    await _storage.deleteSessionToken();
  }
}