import '../core/api_constants.dart';
import '../models/reservation_model.dart';
import 'api_client.dart';

/// Service lie aux reservations.
/// - Creer une reservation (POST).
/// - Lister les reservations du client (GET).
/// - Details d'une reservation (GET).
/// - Annuler une reservation EN_ATTENTE (DELETE).
class ReservationService {
  final ApiClient _apiClient = ApiClient();

  /// Cree une reservation.
  /// POST /api/reservations/  body: { travailleur: id, service: id }
  /// Le backend met le travailleur INDISPONIBLE et notifie les agents.
  /// Retourne la ReservationModel creee.
  Future<ReservationModel> creerReservation({
    required int travailleurId,
    required int serviceId,
  }) async {
    final response = await _apiClient.dio.post(
      ApiConstants.reservations,
      data: {
        'travailleur': travailleurId,
        'service': serviceId,
      },
    );

    if (response.statusCode == 201) {
      // Reponse : { message, reservation: {...} }
      return ReservationModel.fromJson(response.data['reservation']);
    }

    // En cas d'erreur, on extrait un message lisible
    throw Exception(_extraireErreur(response.data));
  }

  /// Liste les reservations du client connecte.
  /// GET /api/reservations/
  Future<List<ReservationModel>> getMesReservations() async {
    final response = await _apiClient.dio.get(ApiConstants.reservations);

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      return data.map((json) => ReservationModel.fromJson(json)).toList();
    }

    throw Exception('Impossible de charger vos reservations.');
  }

  /// Details d'une reservation.
  /// GET /api/reservations/`<id>`/
  Future<ReservationModel> getReservation(int id) async {
    final response = await _apiClient.dio.get(
      '${ApiConstants.reservations}$id/',
    );

    if (response.statusCode == 200) {
      return ReservationModel.fromJson(response.data);
    }

    throw Exception('Impossible de charger la reservation.');
  }

  /// Annule une reservation EN_ATTENTE.
  /// DELETE /api/reservations/`<id>`/
  Future<void> annulerReservation(int id) async {
    final response = await _apiClient.dio.delete(
      '${ApiConstants.reservations}$id/',
    );

    if (response.statusCode == 200) {
      return;
    }

    throw Exception(_extraireErreur(response.data));
  }

  /// Transforme la reponse d'erreur du backend en message lisible.
  /// Le backend renvoie soit { "error": "..." },
  /// soit une liste d'erreurs de validation (non_field_errors, etc.).
  String _extraireErreur(dynamic data) {
    if (data == null) return 'Une erreur est survenue.';

    if (data is Map) {
      if (data['error'] != null) {
        return data['error'].toString();
      }
      // Erreurs de validation DRF (ex: non_field_errors)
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

    if (data is List && data.isNotEmpty) {
      return data.join('\n');
    }

    return 'Une erreur est survenue.';
  }
}