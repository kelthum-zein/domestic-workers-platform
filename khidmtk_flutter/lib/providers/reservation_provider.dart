import 'package:flutter/material.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';

/// Gere l'etat lie aux reservations :
/// - Creation d'une reservation (etape 9).
/// - Liste "Mes reservations" + annulation (etape 11).
class ReservationProvider extends ChangeNotifier {
  final ReservationService _service = ReservationService();

  // ===== Etat de creation (etape 9) =====
  bool _isCreating = false;
  String? _errorMessage;
  ReservationModel? _derniereReservation;

  bool get isCreating => _isCreating;
  String? get errorMessage => _errorMessage;
  ReservationModel? get derniereReservation => _derniereReservation;

  // ===== Etat de la liste (etape 11) =====
  List<ReservationModel> _reservations = [];
  bool _isLoading = false;
  String? _listeError;

  List<ReservationModel> get reservations => _reservations;
  bool get isLoading => _isLoading;
  String? get listeError => _listeError;

  /// Cree une reservation. Retourne true en cas de succes. (etape 9)
  Future<bool> creerReservation({
    required int travailleurId,
    required int serviceId,
  }) async {
    _isCreating = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final reservation = await _service.creerReservation(
        travailleurId: travailleurId,
        serviceId: serviceId,
      );
      _derniereReservation = reservation;
      _isCreating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isCreating = false;
      notifyListeners();
      return false;
    }
  }

  /// Charge la liste des reservations du client. (etape 11)
  Future<void> chargerMesReservations() async {
    _isLoading = true;
    _listeError = null;
    notifyListeners();

    try {
      _reservations = await _service.getMesReservations();
    } catch (e) {
      _listeError = e.toString().replaceFirst('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Annule une reservation EN_ATTENTE. Retourne true en cas de succes.
  Future<bool> annulerReservation(int id) async {
    try {
      await _service.annulerReservation(id);
      // On recharge la liste pour refleter le changement
      await chargerMesReservations();
      return true;
    } catch (e) {
      _listeError = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  /// Efface le message d'erreur de creation.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}