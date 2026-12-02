import '../core/api_constants.dart';
import '../models/user_model.dart';
import 'api_client.dart';
import 'token_storage.dart';

/// Service d'authentification : contient tous les appels API lies
/// a l'inscription, la connexion, le profil (/me/), l'OTP et le reset.
class AuthService {
  final ApiClient _apiClient = ApiClient();

  /// Inscription d'un CLIENT.
  /// Le backend cree le compte NON verifie et envoie un code OTP.
  /// Il ne renvoie PLUS de tokens ici (verification requise).
  /// Reponse attendue : { message, phone, verification_requise }
  /// Retourne le numero de telephone (pour l'ecran de verification).
  Future<String> register({
    required String username,
    required String phone,
    required String password,
  }) async {
    final response = await _apiClient.dio.post(
      ApiConstants.register,
      data: {
        'username': username,
        'phone': phone,
        'password': password,
        'role': 'CLIENT', // toujours CLIENT (impose par le backend)
      },
    );

    if (response.statusCode == 201) {
      // Le compte est cree, un code OTP a ete envoye.
      // On retourne le telephone pour l'ecran de saisie du code.
      return response.data['phone']?.toString() ?? phone;
    }

    throw Exception(_extraireErreur(response.data));
  }

  /// Verifie le code OTP envoye a l'inscription.
  /// Si valide : le backend active le compte et renvoie les tokens.
  /// Reponse attendue : { message, user, tokens }
  /// Retourne le UserModel (et enregistre les tokens).
  Future<UserModel> verifierOtp({
    required String phone,
    required String code,
  }) async {
    final response = await _apiClient.dio.post(
      ApiConstants.verifierOtp,
      data: {
        'phone': phone,
        'code': code,
      },
    );

    if (response.statusCode == 200) {
      final tokens = response.data['tokens'];
      await TokenStorage.saveTokens(
        access: tokens['access'],
        refresh: tokens['refresh'],
      );
      return UserModel.fromJson(response.data['user']);
    }

    throw Exception(_extraireErreur(response.data));
  }

  /// Renvoie un nouveau code OTP (inscription) au telephone donne.
  Future<void> renvoyerOtp({required String phone}) async {
    final response = await _apiClient.dio.post(
      ApiConstants.renvoyerOtp,
      data: {'phone': phone},
    );

    if (response.statusCode != 200) {
      throw Exception(_extraireErreur(response.data));
    }
  }

  /// Mot de passe oublie - etape 1 : envoie un code OTP au telephone.
  /// Le backend verifie qu'un compte existe.
  Future<void> motDePasseOublie({required String phone}) async {
    final response = await _apiClient.dio.post(
      ApiConstants.motDePasseOublie,
      data: {'phone': phone},
    );

    if (response.statusCode != 200) {
      throw Exception(_extraireErreur(response.data));
    }
  }

  /// Mot de passe oublie - etape 2 : verifie le code (sans changer le mot de passe).
  Future<void> verifierResetOtp({
    required String phone,
    required String code,
  }) async {
    final response = await _apiClient.dio.post(
      ApiConstants.verifierResetOtp,
      data: {
        'phone': phone,
        'code': code,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(_extraireErreur(response.data));
    }
  }

  /// Mot de passe oublie - etape 3 : enregistre le nouveau mot de passe.
  Future<void> nouveauMotDePasse({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    final response = await _apiClient.dio.post(
      ApiConstants.nouveauMotDePasse,
      data: {
        'phone': phone,
        'code': code,
        'new_password': newPassword,
      },
    );

    if (response.statusCode != 200) {
      throw Exception(_extraireErreur(response.data));
    }
  }

  /// Connexion (login).
  /// Reponse attendue : { message, user, tokens: { access, refresh } }
  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    final response = await _apiClient.dio.post(
      ApiConstants.login,
      data: {
        'username': username,
        'password': password,
      },
    );

    if (response.statusCode == 200) {
      final tokens = response.data['tokens'];
      await TokenStorage.saveTokens(
        access: tokens['access'],
        refresh: tokens['refresh'],
      );
      return UserModel.fromJson(response.data['user']);
    }

    throw Exception(_extraireErreur(response.data));
  }

  /// Recupere les informations de l'utilisateur connecte via GET /api/auth/me/.
  Future<UserModel> getMe() async {
    final response = await _apiClient.dio.get(ApiConstants.me);

    if (response.statusCode == 200) {
      return UserModel.fromJson(response.data);
    }

    throw Exception('Session expiree');
  }

  /// Met a jour le profil via PATCH /api/auth/me/.
  Future<UserModel> updateProfile({
    required String username,
    required String phone,
    String? currentPassword,
    String? newPassword,
    String? confirmPassword,
  }) async {
    final Map<String, dynamic> data = {
      'username': username,
      'phone': phone,
    };

    if (newPassword != null && newPassword.isNotEmpty) {
      data['current_password'] = currentPassword ?? '';
      data['new_password'] = newPassword;
      data['confirm_password'] = confirmPassword ?? '';
    }

    final response = await _apiClient.dio.patch(
      ApiConstants.me,
      data: data,
    );

    if (response.statusCode == 200) {
      return UserModel.fromJson(response.data['user']);
    }

    throw Exception(_extraireErreur(response.data));
  }

  /// Deconnexion : on supprime les tokens enregistres.
  Future<void> logout() async {
    await TokenStorage.clear();
  }

  /// Transforme la reponse d'erreur du backend en message lisible.
  String _extraireErreur(dynamic data) {
    if (data == null) return 'Une erreur est survenue.';

    if (data is Map) {
      if (data['error'] != null) {
        return data['error'].toString();
      }
      if (data['errors'] != null) {
        final errors = data['errors'];
        if (errors is List && errors.isNotEmpty) {
          return errors.join('\n');
        }
        return errors.toString();
      }
      final List<String> messages = [];
      data.forEach((key, value) {
        if (value is List) {
          messages.addAll(value.map((e) => e.toString()));
        } else {
          messages.add(value.toString());
        }
      });
      if (messages.isNotEmpty) {
        return messages.join('\n');
      }
    }

    return 'Une erreur est survenue.';
  }
}