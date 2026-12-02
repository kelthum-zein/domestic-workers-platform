/// Modele Paiement, identique a PaiementSerializer dans le backend.
/// Champs : id, reservation, montant, methode, statut, justificatif
class PaiementModel {
  final int id;
  final int reservation; // id de la reservation
  final double montant;
  final String methode; // VIREMENT / ESPECES
  final String statut; // EN_ATTENTE / VALIDE / REFUSE
  final String? justificatif; // chemin/URL de l'image (peut etre null)

  PaiementModel({
    required this.id,
    required this.reservation,
    required this.montant,
    required this.methode,
    required this.statut,
    this.justificatif,
  });

  factory PaiementModel.fromJson(Map<String, dynamic> json) {
    return PaiementModel(
      id: json['id'],
      reservation: json['reservation'],
      montant: json['montant'] == null
          ? 0.0
          : (json['montant'] as num).toDouble(),
      methode: json['methode'] ?? '',
      statut: json['statut'] ?? '',
      justificatif: json['justificatif'],
    );
  }
}