import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/notification_service.dart';

/// Gere l'etat des notifications :
/// - La liste des notifications.
/// - Le nombre de non lues (pour le badge dans la barre du bas).
/// - Les ids qui etaient non lus a l'ouverture (pour le surlignage),
///   comme le site qui met en evidence les non-lues lors de la visite.
class NotificationProvider extends ChangeNotifier {
  final NotificationService _service = NotificationService();

  List<NotificationModel> _notifications = [];
  Set<int> _idsNonLusAvant = {}; // ids non lus au moment de l'ouverture
  int _unreadCount = 0;
  bool _isLoading = false;
  String? _errorMessage;

  List<NotificationModel> get notifications => _notifications;
  Set<int> get idsNonLusAvant => _idsNonLusAvant;
  int get unreadCount => _unreadCount;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Rafraichit uniquement le compteur de non lus (pour le badge).
  /// Utilise au demarrage et apres certaines actions.
  Future<void> rafraichirCompteur() async {
    try {
      _unreadCount = await _service.getUnreadCount();
      notifyListeners();
    } catch (_) {
      // En cas d'erreur du compteur, on n'interrompt pas l'app.
    }
  }

  /// Ouvre la page notifications :
  /// 1. charge la liste,
  /// 2. memorise les non-lues (pour le surlignage),
  /// 3. marque tout comme lu (comme le site),
  /// 4. remet le compteur a zero.
  Future<void> chargerEtMarquerLu() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1 + 2 : charger et memoriser les non-lues AVANT de marquer lu
      _notifications = await _service.getNotifications();
      _idsNonLusAvant = _notifications
          .where((n) => !n.lu)
          .map((n) => n.id)
          .toSet();

      // 3 : marquer tout comme lu cote backend
      if (_idsNonLusAvant.isNotEmpty) {
        await _service.marquerToutLu();
      }

      // 4 : le compteur devient 0
      _unreadCount = 0;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Exception: ', '');
    }

    _isLoading = false;
    notifyListeners();
  }
}