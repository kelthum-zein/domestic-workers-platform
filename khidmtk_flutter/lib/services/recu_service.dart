import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../core/api_constants.dart';
import 'api_client.dart';

// Imports conditionnels : on charge la bonne implementation
// selon la plateforme (web ou mobile/desktop).
import 'recu_ouvreur_stub.dart'
if (dart.library.io) 'recu_ouvreur_io.dart'
if (dart.library.html) 'recu_ouvreur_web.dart';

/// Service de telechargement et ouverture du recu PDF d'un paiement.
/// Fonctionne sur Chrome (web) ET sur emulateur/telephone (mobile).
class RecuService {
  final ApiClient _apiClient = ApiClient();

  /// Telecharge le recu d'un paiement et l'ouvre.
  /// GET /api/paiements/{paiementId}/recu/
  Future<void> telechargerEtOuvrirRecu(int paiementId) async {
    // 1. Telecharger le PDF en octets (avec le token JWT via ApiClient).
    final response = await _apiClient.dio.get(
      '${ApiConstants.paiements}$paiementId/recu/',
      options: Options(responseType: ResponseType.bytes),
    );

    if (response.statusCode != 200) {
      throw Exception('Impossible de telecharger le recu.');
    }

    final Uint8List octets = Uint8List.fromList(response.data as List<int>);
    final String nomFichier = 'recu_khidmatak_$paiementId.pdf';

    // 2. Ouvrir le PDF selon la plateforme (web ou mobile).
    //    La fonction 'ouvrirRecuPdf' a deux implementations :
    //    - web : ouvre dans un nouvel onglet du navigateur.
    //    - mobile : enregistre puis ouvre avec le lecteur PDF.
    await ouvrirRecuPdf(octets, nomFichier);
  }
}