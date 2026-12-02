import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/token_storage.dart';

/// Gere l'etat d'authentification dans toute l'application via Provider.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _user; // utilisateur courant (null si non connecte)
  bool _isLoading = false; // indique un appel API en cours
  String? _errorMessage; // dernier message d'erreur (pour l'afficher)

  // Getters publics pour les ecrans
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _user != null;

  /// Au demarrage de l'app : verifie s'il existe un token et tente
  /// de restaurer la session via /me/.
  Future<bool> tryAutoLogin() async {
    final hasToken = await TokenStorage.hasToken();
    if (!hasToken) {
      return false;
    }

    try {
      final user = await _authService.getMe();
      if (!user.isClient) {
        await _authService.logout();
        return false;
      }
      _user = user;
      notifyListeners();
      return true;
    } catch (e) {
      await _authService.logout();
      return false;
    }
  }

  /// Connexion. Retourne true en cas de succes.
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final user = await _authService.login(
        username: username,
        password: password,
      );

      if (!user.isClient) {
        _errorMessage =
        'Cette application est reservee aux clients uniquement.';
        await _authService.logout();
        _setLoading(false);
        return false;
      }

      _user = user;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _nettoyerMessage(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Inscription. Le compte est cree NON verifie et un code OTP est envoye.
  /// Retourne le numero de telephone en cas de succes (pour l'ecran OTP),
  /// ou null en cas d'echec.
  Future<String?> register({
    required String username,
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final telephone = await _authService.register(
        username: username,
        phone: phone,
        password: password,
      );
      _setLoading(false);
      return telephone;
    } catch (e) {
      _errorMessage = _nettoyerMessage(e.toString());
      _setLoading(false);
      return null;
    }
  }

  /// Verifie le code OTP (inscription). Si valide : connecte l'utilisateur.
  /// Retourne true en cas de succes.
  Future<bool> verifierOtp({
    required String phone,
    required String code,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final user = await _authService.verifierOtp(phone: phone, code: code);

      if (!user.isClient) {
        _errorMessage =
        'Cette application est reservee aux clients uniquement.';
        await _authService.logout();
        _setLoading(false);
        return false;
      }

      _user = user;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _nettoyerMessage(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Renvoie un nouveau code OTP (inscription). Retourne true en cas de succes.
  Future<bool> renvoyerOtp({required String phone}) async {
    _errorMessage = null;
    try {
      await _authService.renvoyerOtp(phone: phone);
      return true;
    } catch (e) {
      _errorMessage = _nettoyerMessage(e.toString());
      return false;
    }
  }

  /// Mot de passe oublie - etape 1 : envoie le code. Retourne true si succes.
  Future<bool> motDePasseOublie({required String phone}) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.motDePasseOublie(phone: phone);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _nettoyerMessage(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Mot de passe oublie - etape 2 : verifie le code. Retourne true si succes.
  Future<bool> verifierResetOtp({
    required String phone,
    required String code,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.verifierResetOtp(phone: phone, code: code);
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _nettoyerMessage(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Mot de passe oublie - etape 3 : enregistre le nouveau mot de passe.
  Future<bool> nouveauMotDePasse({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.nouveauMotDePasse(
        phone: phone,
        code: code,
        newPassword: newPassword,
      );
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _nettoyerMessage(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Met a jour le profil de l'utilisateur connecte.
  Future<bool> updateProfile({
    required String username,
    required String phone,
    String? currentPassword,
    String? newPassword,
    String? confirmPassword,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final user = await _authService.updateProfile(
        username: username,
        phone: phone,
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );
      _user = user;
      _setLoading(false);
      return true;
    } catch (e) {
      _errorMessage = _nettoyerMessage(e.toString());
      _setLoading(false);
      return false;
    }
  }

  /// Deconnexion.
  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  /// Efface le message d'erreur.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ===== Methodes privees =====

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _nettoyerMessage(String message) {
    return message.replaceFirst('Exception: ', '');
  }
}