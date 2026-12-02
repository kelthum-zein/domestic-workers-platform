/// Modele Reservation, identique a ReservationSerializer dans le backend.
/// Champs : id, client_username, travailleur, travailleur_nom,
///          service, service_nom, date, statut,
///          a_paiement, a_evaluation, note_evaluation, paiement_id
class ReservationModel {
  final int id;
  final String clientUsername; // client_username
  final int travailleur; // id du travailleur
  final String travailleurNom; // travailleur_nom
  final int service; // id du service
  final String serviceNom; // service_nom
  final String date; // date (format texte renvoye par l'API)
  final String statut; // EN_ATTENTE / CONFIRMEE / TERMINEE / ANNULEE
  final bool aPaiement; // a_paiement : un paiement existe-t-il ?
  final bool aEvaluation; // a_evaluation : une evaluation existe-t-elle ?
  final int? noteEvaluation; // note_evaluation : la note (ou null)
  final int? paiementId; // paiement_id : l'id du paiement (ou null)

  ReservationModel({
    required this.id,
    required this.clientUsername,
    required this.travailleur,
    required this.travailleurNom,
    required this.service,
    required this.serviceNom,
    required this.date,
    required this.statut,
    required this.aPaiement,
    required this.aEvaluation,
    this.noteEvaluation,
    this.paiementId,
  });

  factory ReservationModel.fromJson(Map<String, dynamic> json) {
    return ReservationModel(
      id: json['id'],
      clientUsername: json['client_username'] ?? '',
      travailleur: json['travailleur'],
      travailleurNom: json['travailleur_nom'] ?? '',
      service: json['service'],
      serviceNom: json['service_nom'] ?? '',
      date: json['date'] ?? '',
      statut: json['statut'] ?? '',
      aPaiement: json['a_paiement'] ?? false,
      aEvaluation: json['a_evaluation'] ?? false,
      noteEvaluation: json['note_evaluation'],
      paiementId: json['paiement_id'],
    );
  }
}