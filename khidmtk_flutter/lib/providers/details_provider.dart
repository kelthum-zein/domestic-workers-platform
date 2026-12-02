import 'package:flutter/material.dart';
import '../models/travailleur_model.dart';
import '../models/travailleur_service_model.dart';
import '../models/evaluation_model.dart';
import '../services/travailleur_service.dart';

/// Gere l'etat de la page de details d'un travailleur.
/// Rassemble les 3 appels API (details, services, evaluations)
/// et expose un seul etat (chargement / erreur / donnees).
class DetailsProvider extends ChangeNotifier {
  final TravailleurService _service = TravailleurService();

  // Donnees
  TravailleurModel? _travailleur;
  List<TravailleurServiceModel> _services = [];
  List<EvaluationModel> _evaluations = [];

  // Etat
  bool _isLoading = false;
  String? _errorMessage;

  // Getters publics
  TravailleurModel? get travailleur => _travailleur;
  List<TravailleurServiceModel> get services => _services;
  List<EvaluationModel> get evaluations => _evaluations;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Charge toutes les donnees de la page details pour un travailleur donne.
  Future<void> charger(int travailleurId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // On lance les 3 appels en parallele pour aller plus vite
      final resultats = await Future.wait([
        _service.getTravailleurDetail(travailleurId),
        _service.getServicesTravailleur(travailleurId),
        _service.getEvaluationsTravailleur(travailleurId),
      ]);

      _travailleur = resultats[0] as TravailleurModel;
      _services = resultats[1] as List<TravailleurServiceModel>;
      _evaluations = resultats[2] as List<EvaluationModel>;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Reinitialise l'etat (utile en quittant la page).
  void reset() {
    _travailleur = null;
    _services = [];
    _evaluations = [];
    _errorMessage = null;
    _isLoading = false;
  }
}