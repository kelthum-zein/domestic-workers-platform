import 'package:flutter/material.dart';
import '../models/travailleur_model.dart';
import '../models/service_model.dart';
import '../services/travailleur_service.dart';

/// Gere l'etat de la page d'accueil (liste des travailleurs + filtres).
/// - Charge les travailleurs DISPONIBLES et les services.
/// - Applique les filtres (service, langue, nationalite) cote backend.
/// - Applique la recherche par nom cote client.
/// - Construit dynamiquement les listes de langues et nationalites
///   a partir des travailleurs reellement presents (pas de liste fixe),
///   exactement comme le site web.
class TravailleurProvider extends ChangeNotifier {
  final TravailleurService _service = TravailleurService();

  // ===== Donnees =====
  List<TravailleurModel> _travailleurs = []; // resultat affiche (apres recherche nom)
  List<TravailleurModel> _tousTravailleurs = []; // tous ceux renvoyes par l'API
  List<ServiceModel> _services = []; // pour le filtre par service

  // ===== Etat =====
  bool _isLoading = false;
  String? _errorMessage;

  // ===== Filtres actuels =====
  String _searchQuery = '';
  int? _serviceFilterId; // id du service choisi (null = Tous)
  String? _langueFilter; // langue choisie (null = toutes)
  String? _nationaliteFilter; // nationalite choisie (null = toutes)

  // ===== Getters publics =====
  List<TravailleurModel> get travailleurs => _travailleurs;
  List<ServiceModel> get services => _services;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get total => _travailleurs.length;

  String get searchQuery => _searchQuery;
  int? get serviceFilterId => _serviceFilterId;
  String? get langueFilter => _langueFilter;
  String? get nationaliteFilter => _nationaliteFilter;

  /// Liste des langues presentes reellement chez les travailleurs charges.
  /// Unifiee : chaque langue une seule fois, 1ere lettre en majuscule.
  /// (Meme logique que le site : une langue qui n'existe plus disparait.)
  List<String> get languesDisponibles {
    final Set<String> set = {};
    for (final t in _tousTravailleurs) {
      for (final langue in t.languesList) {
        if (langue.isNotEmpty) {
          // Unification : 1ere lettre majuscule, reste minuscule
          final normalisee =
              langue[0].toUpperCase() + langue.substring(1).toLowerCase();
          set.add(normalisee);
        }
      }
    }
    final list = set.toList()..sort();
    return list;
  }

  /// Liste des nationalites presentes reellement (telles quelles, sans modif).
  List<String> get nationalitesDisponibles {
    final Set<String> set = {};
    for (final t in _tousTravailleurs) {
      if (t.nationalite.trim().isNotEmpty) {
        set.add(t.nationalite.trim());
      }
    }
    final list = set.toList()..sort();
    return list;
  }

  /// Chargement initial : services + travailleurs disponibles.
  Future<void> chargerInitial() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      // On charge les services (pour les chips) une seule fois
      _services = await _service.getServices();
      // Puis les travailleurs avec les filtres actuels
      await _chargerTravailleurs();
    } catch (e) {
      _errorMessage = _nettoyer(e.toString());
    }
    _setLoading(false);
  }

  /// Recharge les travailleurs selon les filtres actuels (cote backend),
  /// puis applique la recherche par nom (cote client).
  Future<void> _chargerTravailleurs() async {
    // On affiche toujours les travailleurs DISPONIBLES sur l'accueil
    // (comme le site).
    _tousTravailleurs = await _service.getTravailleurs(
      statut: 'DISPONIBLE',
      langue: _langueFilter,
      nationalite: _nationaliteFilter,
      serviceId: _serviceFilterId,
    );
    _appliquerRecherche();
  }

  /// Applique la recherche par nom sur la liste chargee.
  void _appliquerRecherche() {
    if (_searchQuery.trim().isEmpty) {
      _travailleurs = List.from(_tousTravailleurs);
    } else {
      final q = _searchQuery.toLowerCase();
      _travailleurs = _tousTravailleurs
          .where((t) => t.nom.toLowerCase().contains(q))
          .toList();
    }
  }

  // ===== Actions appelees par l'ecran =====

  /// Recherche par nom (cote client, pas besoin de rappeler l'API).
  void rechercher(String query) {
    _searchQuery = query;
    _appliquerRecherche();
    notifyListeners();
  }

  /// Choisir un service (ou null pour "Tous"). Recharge depuis l'API.
  Future<void> filtrerParService(int? serviceId) async {
    _serviceFilterId = serviceId;
    await _rechargerAvecFiltres();
  }

  /// Choisir une langue (ou null pour toutes). Recharge depuis l'API.
  Future<void> filtrerParLangue(String? langue) async {
    _langueFilter = langue;
    await _rechargerAvecFiltres();
  }

  /// Choisir une nationalite (ou null pour toutes). Recharge depuis l'API.
  Future<void> filtrerParNationalite(String? nationalite) async {
    _nationaliteFilter = nationalite;
    await _rechargerAvecFiltres();
  }

  /// Recharge avec les filtres actuels (utilise apres un changement de filtre).
  Future<void> _rechargerAvecFiltres() async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _chargerTravailleurs();
    } catch (e) {
      _errorMessage = _nettoyer(e.toString());
    }
    _setLoading(false);
  }

  /// Rafraichir manuellement (pull to refresh).
  Future<void> rafraichir() async {
    await _rechargerAvecFiltres();
  }

  // ===== Methodes privees =====

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  String _nettoyer(String message) {
    return message.replaceFirst('Exception: ', '');
  }
}