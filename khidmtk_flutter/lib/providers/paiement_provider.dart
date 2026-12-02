import 'package:flutter/material.dart';
import '../models/paiement_model.dart';
import '../services/paiement_service.dart';

/// Gere l'etat lie au paiement (creation).
class PaiementProvider extends ChangeNotifier {
  final PaiementService _service = PaiementService();

  bool _isSending = false;
  String? _errorMessage;
  PaiementModel? _dernierPaiement;

  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;
  PaiementModel? get dernierPaiement => _dernierPaiement;

  /// Envoie un paiement. Retourne true en cas de succes.
  Future<bool> envoyerPaiement({
    required int reservationId,
    required double montant,
    required String methode,
    List<int>? justificatifBytes,
    String? justificatifNom,
  }) async {
    _isSending = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final paiement = await _service.creerPaiement(
        reservationId: reservationId,
        montant: montant,
        methode: methode,
        justificatifBytes: justificatifBytes,
        justificatifNom: justificatifNom,
      );
      _dernierPaiement = paiement;
      _isSending = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
      _isSending = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}