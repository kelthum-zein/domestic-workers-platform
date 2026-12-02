/// Modele Evaluation, identique a EvaluationSerializer dans le backend.
/// Champs : id, client_username, travailleur, travailleur_nom,
///          reservation, note, commentaire, date_creation
/// La note est sur une echelle de 1 a 7.
class EvaluationModel {
  final int id;
  final String clientUsername; // client_username
  final int travailleur; // id du travailleur
  final String travailleurNom; // travailleur_nom
  final int reservation; // id de la reservation
  final int note; // de 1 a 7
  final String? commentaire;
  final String dateCreation; // date_creation

  EvaluationModel({
    required this.id,
    required this.clientUsername,
    required this.travailleur,
    required this.travailleurNom,
    required this.reservation,
    required this.note,
    this.commentaire,
    required this.dateCreation,
  });

  factory EvaluationModel.fromJson(Map<String, dynamic> json) {
    return EvaluationModel(
      id: json['id'],
      clientUsername: json['client_username'] ?? '',
      travailleur: json['travailleur'],
      travailleurNom: json['travailleur_nom'] ?? '',
      reservation: json['reservation'],
      note: json['note'] ?? 0,
      commentaire: json['commentaire'],
      dateCreation: json['date_creation'] ?? '',
    );
  }
}