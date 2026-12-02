import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Responsable unique du stockage securise des tokens JWT.
/// Utilise flutter_secure_storage pour garder l'access et le refresh token.
///
/// Le backend renvoie les tokens sous la forme :
///   "tokens": { "access": "...", "refresh": "..." }
class TokenStorage {
  // Instance du stockage securise
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  // Cles utilisees pour enregistrer les tokens
  static const String _accessKey = 'access_token';
  static const String _refreshKey = 'refresh_token';

  /// Enregistre les deux tokens apres login ou register.
  static Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    await _storage.write(key: _accessKey, value: access);
    await _storage.write(key: _refreshKey, value: refresh);
  }

  /// Met a jour uniquement l'access token (apres un refresh).
  static Future<void> saveAccessToken(String access) async {
    await _storage.write(key: _accessKey, value: access);
  }

  /// Lit l'access token (ou null s'il n'existe pas).
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: _accessKey);
  }

  /// Lit le refresh token (ou null s'il n'existe pas).
  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshKey);
  }

  /// Indique s'il existe un access token enregistre.
  static Future<bool> hasToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Supprime tous les tokens (lors de la deconnexion).
  static Future<void> clear() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}