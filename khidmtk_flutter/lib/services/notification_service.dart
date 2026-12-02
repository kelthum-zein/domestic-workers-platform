import '../core/api_constants.dart';
import '../models/notification_model.dart';
import 'api_client.dart';

/// Service lie aux notifications.
/// - Liste des notifications de l'utilisateur.
/// - Nombre de notifications non lues (pour le badge).
/// - Marquer toutes les notifications comme lues.
class NotificationService {
  final ApiClient _apiClient = ApiClient();

  /// Recupere la liste des notifications.
  /// GET /api/notifications/ (deja triees : plus recentes en premier)
  Future<List<NotificationModel>> getNotifications() async {
    final response = await _apiClient.dio.get(ApiConstants.notifications);

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      return data.map((json) => NotificationModel.fromJson(json)).toList();
    }

    throw Exception('Impossible de charger les notifications.');
  }

  /// Recupere le nombre de notifications non lues.
  /// GET /api/notifications/unread-count/
  /// Reponse attendue : { "count": N } (ou un entier direct).
  Future<int> getUnreadCount() async {
    final response =
    await _apiClient.dio.get(ApiConstants.notificationsUnreadCount);

    if (response.statusCode == 200) {
      final data = response.data;
      // On gere les deux formats possibles : { "count": N } ou N directement.
      if (data is Map && data['count'] != null) {
        return data['count'] as int;
      }
      if (data is int) {
        return data;
      }
      if (data is Map && data['unread_count'] != null) {
        return data['unread_count'] as int;
      }
      return 0;
    }

    throw Exception('Impossible de charger le compteur.');
  }

  /// Marque toutes les notifications comme lues.
  /// PATCH /api/notifications/read-all/
  Future<void> marquerToutLu() async {
    final response =
    await _apiClient.dio.patch(ApiConstants.notificationsReadAll);

    if (response.statusCode == 200) {
      return;
    }

    throw Exception('Impossible de marquer les notifications comme lues.');
  }
}