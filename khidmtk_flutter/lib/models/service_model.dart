/// Modele Service, identique a ServiceSerializer dans le backend.
/// Champs : id, nom, description, prix_service
/// prix_service = frais bureau (ce que le client paie reellement).
class ServiceModel {
  final int id;
  final String nom;
  final String description;
  final double prixService; // prix_service (frais bureau)

  ServiceModel({
    required this.id,
    required this.nom,
    required this.description,
    required this.prixService,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['id'],
      nom: json['nom'] ?? '',
      description: json['description'] ?? '',
      prixService: json['prix_service'] == null
          ? 0.0
          : (json['prix_service'] as num).toDouble(),
    );
  }
}