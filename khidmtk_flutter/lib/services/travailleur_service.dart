import '../core/api_constants.dart';
import '../models/travailleur_model.dart';
import '../models/service_model.dart';
import '../models/travailleur_service_model.dart';
import '../models/evaluation_model.dart';
import 'api_client.dart';

/// Service lie aux travailleurs, services et evaluations.
/// - Liste des travailleurs (avec filtres) + liste des services (etape 7).
/// - Details d'un travailleur, ses services (2 prix), ses evaluations (etape 8).
class TravailleurService {
  final ApiClient _apiClient = ApiClient();

  /// Recupere la liste des travailleurs depuis GET /api/travailleurs/.
  /// Filtres optionnels (memes noms que le backend) :
  /// - statut       : DISPONIBLE / INDISPONIBLE...
  /// - langue       : langue (icontains, insensible a la casse)
  /// - nationalite  : nationalite (icontains)
  /// - serviceId    : id du service (le backend filtre par service_id)
  Future<List<TravailleurModel>> getTravailleurs({
    String? statut,
    String? langue,
    String? nationalite,
    int? serviceId,
  }) async {
    final Map<String, dynamic> params = {};
    if (statut != null && statut.isNotEmpty) params['statut'] = statut;
    if (langue != null && langue.isNotEmpty) params['langue'] = langue;
    if (nationalite != null && nationalite.isNotEmpty) {
      params['nationalite'] = nationalite;
    }
    if (serviceId != null) params['service'] = serviceId;

    final response = await _apiClient.dio.get(
      ApiConstants.travailleurs,
      queryParameters: params,
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      return data.map((json) => TravailleurModel.fromJson(json)).toList();
    }

    throw Exception('Impossible de charger les travailleurs.');
  }

  /// Recupere la liste des services depuis GET /api/services/.
  /// Utilise pour remplir le filtre par service (chips).
  Future<List<ServiceModel>> getServices() async {
    final response = await _apiClient.dio.get(ApiConstants.services);

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      return data.map((json) => ServiceModel.fromJson(json)).toList();
    }

    throw Exception('Impossible de charger les services.');
  }

  /// Recupere les details d'un seul travailleur.
  /// GET /api/travailleurs/`<id>`/
  Future<TravailleurModel> getTravailleurDetail(int id) async {
    final response = await _apiClient.dio.get(
      '${ApiConstants.travailleurs}$id/',
    );

    if (response.statusCode == 200) {
      return TravailleurModel.fromJson(response.data);
    }

    throw Exception('Impossible de charger les details du travailleur.');
  }

  /// Recupere les services proposes par un travailleur (avec 2 prix).
  /// GET /api/services/travailleurs/`<id>`/
  /// Renvoie une liste de TravailleurServiceModel (service complet + prix_moyen).
  Future<List<TravailleurServiceModel>> getServicesTravailleur(int id) async {
    final response = await _apiClient.dio.get(
      '${ApiConstants.servicesParTravailleur}$id/',
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      return data
          .map((json) => TravailleurServiceModel.fromJson(json))
          .toList();
    }

    throw Exception('Impossible de charger les services du travailleur.');
  }

  /// Recupere les evaluations publiees d'un travailleur.
  /// GET /api/evaluations/travailleur/`<id>`/
  Future<List<EvaluationModel>> getEvaluationsTravailleur(int id) async {
    final response = await _apiClient.dio.get(
      '${ApiConstants.evaluationsParTravailleur}$id/',
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      return data.map((json) => EvaluationModel.fromJson(json)).toList();
    }

    throw Exception('Impossible de charger les evaluations.');
  }
}