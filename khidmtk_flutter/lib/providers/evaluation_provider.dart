import 'package:flutter/material.dart';
import '../services/evaluation_service.dart';

/// Gere l'etat lie a la creation d'une evaluation.
class EvaluationProvider extends ChangeNotifier {
  final EvaluationService _service = EvaluationService();

  bool _isSending = false;
  String? _errorMessage;

  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;

  /// Envoie une evaluation. Retourne true en cas de succes.
  Future<bool> envoyerEvaluation({
    required int reservationId,
    required int note,
    String? commentaire,
  }) async {
    _isSending = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.creerEvaluation(
        reservationId: reservationId,
        note: note,
        commentaire: commentaire,
      );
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