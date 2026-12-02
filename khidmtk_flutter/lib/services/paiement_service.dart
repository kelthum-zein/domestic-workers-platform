import 'package:dio/dio.dart';
import '../core/api_constants.dart';
import '../models/paiement_model.dart';
import 'api_client.dart';

/// Service lie aux paiements.
/// Cree un paiement (POST multipart) avec justificatif optionnel.
/// Le justificatif est envoye sous forme d'octets (bytes), ce qui
/// fonctionne a la fois sur le Web (Chrome) et sur mobile.
class PaiementService {
  final ApiClient _apiClient = ApiClient();

  /// Cree un paiement.
  /// POST /api/paiements/  (multipart/form-data)
  /// Champs : reservation (id), montant, methode, justificatif (optionnel).
  ///
  /// - [justificatifBytes] : octets de l'image (null pour ESPECES).
  /// - [justificatifNom]   : nom du fichier (ex: "preuve.jpg"), pour l'extension.
  Future<PaiementModel> creerPaiement({
    required int reservationId,
    required double montant,
    required String methode,
    List<int>? justificatifBytes,
    String? justificatifNom,
  }) async {
    // On construit les donnees multipart
    final Map<String, dynamic> champs = {
      'reservation': reservationId,
      'montant': montant,
      'methode': methode,
    };

    // On ajoute le justificatif s'il existe (cas VIREMENT)
    if (justificatifBytes != null && justificatifNom != null) {
      champs['justificatif'] = MultipartFile.fromBytes(
        justificatifBytes,
        filename: justificatifNom,
      );
    }

    final formData = FormData.fromMap(champs);

    final response = await _apiClient.dio.post(
      ApiConstants.paiements,
      data: formData,
    );

    if (response.statusCode == 201) {
      // Reponse : { message, paiement: {...} } ou directement le paiement.
      final data = response.data;
      if (data is Map && data['paiement'] != null) {
        return PaiementModel.fromJson(data['paiement']);
      }
      return PaiementModel.fromJson(data);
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