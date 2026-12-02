import 'service_model.dart';

/// Modele TravailleurService, identique a TravailleurServiceSerializer.
/// Source : GET /api/services/travailleurs/{travailleur_id}/
/// Champs : id, service (objet complet), prix_moyen
///
/// - service     : details complets du service (nom, description, prix_service)
/// - prix_moyen  : prix indicatif negocie directement (peut etre null)
class TravailleurServiceModel {
  final int id; // id de la liaison travailleur-service
  final ServiceModel service; // objet Service complet (nested)
  final double? prixMoyen; // prix_moyen (indicatif, peut etre null)

  TravailleurServiceModel({
    required this.id,
    required this.service,
    this.prixMoyen,
  });

  factory TravailleurServiceModel.fromJson(Map<String, dynamic> json) {
    return TravailleurServiceModel(
      id: json['id'],
      // Le service est un objet imbrique, on le transforme via ServiceModel
      service: ServiceModel.fromJson(json['service']),
      prixMoyen: json['prix_moyen'] == null
          ? null
          : (json['prix_moyen'] as num).toDouble(),
    );
  }
}