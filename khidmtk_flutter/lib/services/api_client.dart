import 'package:dio/dio.dart';
import '../core/api_constants.dart';
import 'token_storage.dart';

/// Client HTTP unifie base sur Dio.
/// - Ajoute automatiquement l'access token dans l'en-tete Authorization.
/// - Si le token a expire (erreur 401), il le renouvelle via le refresh token
///   grace a la route /api/auth/token/refresh/, puis rejoue la requete.
/// Tous les services (auth, travailleurs, reservations...) utilisent ce client.
class ApiClient {
  // Instance unique partagee dans toute l'application (singleton simple)
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late final Dio dio;

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 20),
        // On accepte les reponses meme en cas de code d'erreur,
        // pour gerer les messages d'erreur nous-memes.
        validateStatus: (status) => status != null && status < 500,
      ),
    );

    // Intercepteur : ajoute le token et gere le refresh automatique
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // On ajoute l'access token si disponible
          final token = await TokenStorage.getAccessToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onResponse: (response, handler) async {
          // Si le token a expire, le backend renvoie 401
          if (response.statusCode == 401) {
            final refreshed = await _tryRefreshToken();
            if (refreshed) {
              // On rejoue la requete d'origine avec le nouveau token
              final retryResponse = await _retryRequest(
                response.requestOptions,
              );
              return handler.resolve(retryResponse);
            }
          }
          handler.next(response);
        },
      ),
    );
  }

  /// Tente de renouveler l'access token via le refresh token.
  /// Retourne true en cas de succes.
  Future<bool> _tryRefreshToken() async {
    final refresh = await TokenStorage.getRefreshToken();
    if (refresh == null || refresh.isEmpty) {
      return false;
    }

    try {
      // On utilise un Dio "propre" sans intercepteur pour eviter une boucle
      final refreshDio = Dio(
        BaseOptions(baseUrl: ApiConstants.baseUrl),
      );

      final response = await refreshDio.post(
        ApiConstants.tokenRefresh,
        data: {'refresh': refresh},
      );

      if (response.statusCode == 200 && response.data['access'] != null) {
        await TokenStorage.saveAccessToken(response.data['access']);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Rejoue une requete apres avoir renouvele le token.
  Future<Response> _retryRequest(RequestOptions requestOptions) async {
    final newToken = await TokenStorage.getAccessToken();

    final options = Options(
      method: requestOptions.method,
      headers: {
        ...requestOptions.headers,
        'Authorization': 'Bearer $newToken',
      },
    );

    return dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }
}