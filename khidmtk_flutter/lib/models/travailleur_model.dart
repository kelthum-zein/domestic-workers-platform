/// Modele Travailleur, identique a TravailleurSerializer dans le backend.
/// Champs : id, nom, nationalite, experience, langues, statut,
///          note_moyenne, services_list, nombre_avis
/// Remarque : langues est un texte separe par des virgules.
class TravailleurModel {
  final int id;
  final String nom;
  final String nationalite;
  final String experience;
  final String langues; // texte separe par des virgules, ex : "Arabe, Francais"
  final String statut; // DISPONIBLE / RESERVE / INDISPONIBLE
  final double? noteMoyenne; // note_moyenne (peut etre null si aucune evaluation)
  final List<String> servicesList; // services_list (noms des services)
  final int nombreAvis; // nombre_avis (avis publies)

  TravailleurModel({
    required this.id,
    required this.nom,
    required this.nationalite,
    required this.experience,
    required this.langues,
    required this.statut,
    this.noteMoyenne,
    required this.servicesList,
    required this.nombreAvis,
  });

  factory TravailleurModel.fromJson(Map<String, dynamic> json) {
    return TravailleurModel(
      id: json['id'],
      nom: json['nom'] ?? '',
      nationalite: json['nationalite'] ?? '',
      // experience est un texte (ex: "5 ans de cuisine...")
      experience: json['experience']?.toString() ?? '',
      langues: json['langues'] ?? '',
      statut: json['statut'] ?? '',
      noteMoyenne: json['note_moyenne'] == null
          ? null
          : (json['note_moyenne'] as num).toDouble(),
      servicesList: json['services_list'] == null
          ? <String>[]
          : List<String>.from(json['services_list']),
      nombreAvis: json['nombre_avis'] ?? 0,
    );
  }

  /// Transforme le texte des langues en liste, pour l'afficher en chips.
  List<String> get languesList {
    if (langues.trim().isEmpty) return [];
    return langues
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }
}