import '../core/api_constants.dart';
import '../models/evaluation_model.dart';
import 'api_client.dart';

/// Service lie aux evaluations.
/// Cree une evaluation pour une reservation TERMINEE.
class EvaluationService {
  final ApiClient _apiClient = ApiClient();

  /// Cree une evaluation.
  /// POST /api/evaluations/  body: { reservation: id, note: 1-7, commentaire? }
  /// Le backend deduit le client et le travailleur depuis la reservation.
  /// Retourne l'EvaluationModel creee.
  Future<EvaluationModel> creerEvaluation({
    required int reservationId,
    required int note,
    String? commentaire,
  }) async {
    // On construit le corps. Le commentaire n'est ajoute que s'il existe.
    final Map<String, dynamic> data = {
      'reservation': reservationId,
      'note': note,
    };
    if (commentaire != null && commentaire.trim().isNotEmpty) {
      data['commentaire'] = commentaire.trim();
    }

    final response = await _apiClient.dio.post(
      ApiConstants.evaluations,
      data: data,
    );

    if (response.statusCode == 201) {
      // Reponse : { message, evaluation: {...} }
      return EvaluationModel.fromJson(response.data['evaluation']);
    }

    throw Exception(_extraireErreur(response.data));
  }

  /// Transforme la reponse d'erreur du backend en message lisible.
  String _extraireErreur(dynamic data) {
    if (data == null) return 'Une erreur est survenue.';

    if (data is Map) {
      if (data['error'] != null) {
        return data['error'].toString();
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

    if (data is List && data.isNotEmpty) {
      return data.join('\n');
    }

    return 'Une erreur est survenue.';
  }
}