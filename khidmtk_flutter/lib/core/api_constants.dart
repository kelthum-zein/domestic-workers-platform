/// Toutes les constantes de l'API en un seul endroit.
/// Les noms des routes sont identiques a ceux du backend (config/urls.py).
///
/// Tres important : la valeur de baseUrl est temporaire pour l'instant.
/// On la fixera definitivement a l'etape 3 selon ton mode d'execution
/// (emulateur Android / telephone reel / navigateur Chrome).
class ApiConstants {
  ApiConstants._();

// ===== Adresse de base du backend =====
  // ACTIF : navigateur Chrome (web)
  //static const String baseUrl = 'http://127.0.0.1:8000';

  // Emulateur Android
   //static const String baseUrl = 'http://10.0.2.2:8000';

  // ACTIF : Telephone Android reel (meme reseau Wi-Fi)
  static const String baseUrl = 'http://172.20.10.5:8000';

  // Prefixe de toutes les routes de l'API
  //static const String apiPrefix = '/api';

  // ===== Authentification (users) - /api/auth/ =====
  static const String register = '/api/auth/register/';
  static const String login = '/api/auth/login/';
  static const String tokenRefresh = '/api/auth/token/refresh/';
  static const String me = '/api/auth/me/';

  // ===== OTP - verification du telephone (inscription) =====
  static const String verifierOtp = '/api/auth/verifier-otp/';
  static const String renvoyerOtp = '/api/auth/renvoyer-otp/';

  // ===== OTP - mot de passe oublie (reset) =====
  static const String motDePasseOublie = '/api/auth/mot-de-passe-oublie/';
  static const String verifierResetOtp = '/api/auth/verifier-reset-otp/';
  static const String nouveauMotDePasse = '/api/auth/nouveau-mot-de-passe/';

  // ===== Travailleurs - /api/travailleurs/ =====
  static const String travailleurs = '/api/travailleurs/';
  // Detail : '/api/travailleurs/<id>/'

  // ===== Services - /api/services/ =====
  static const String services = '/api/services/';
  // Services d'un travailleur : '/api/services/travailleurs/<travailleur_id>/'
  static const String servicesParTravailleur = '/api/services/travailleurs/';

  // ===== Reservations - /api/reservations/ =====
  static const String reservations = '/api/reservations/';
  // Detail / annulation : '/api/reservations/<id>/'

  // ===== Paiements - /api/paiements/ =====
  static const String paiements = '/api/paiements/';

  // ===== Evaluations - /api/evaluations/ =====
  static const String evaluations = '/api/evaluations/';
  // Evaluations d'un travailleur : '/api/evaluations/travailleur/<travailleur_id>/'
  static const String evaluationsParTravailleur = '/api/evaluations/travailleur/';

  // ===== Notifications - /api/notifications/ =====
  static const String notifications = '/api/notifications/';
  static const String notificationsUnreadCount = '/api/notifications/unread-count/';
  static const String notificationsReadAll = '/api/notifications/read-all/';
// Notification unique : '/api/notifications/<id>/'
}