/// Tous les textes affiches a l'utilisateur, regroupes en un seul endroit.
/// Toute l'interface est en francais, identique au site web.
class AppStrings {
  AppStrings._();

  // Nom de l'application
  static const String appName = 'Khidmatak';

  // ===== General =====
  static const String loading = 'Chargement...';
  static const String error = 'Une erreur est survenue';
  static const String retry = 'Reessayer';
  static const String cancel = 'Annuler';
  static const String confirm = 'Confirmer';
  static const String save = 'Enregistrer';
  static const String search = 'Rechercher';
  static const String noData = 'Aucune donnee';

  // ===== Connexion (login) =====
  static const String loginTitle = 'Se connecter';
  static const String loginSubtitle = 'Bienvenue sur Khidmatak';
  static const String username = 'Nom d\'utilisateur';
  static const String usernameHint = 'Entrez votre nom d\'utilisateur';
  static const String passHint = 'Entrez votre Mot de pass';

  static const String password = 'Mot de passe';
  static const String loginButton = 'Se connecter';
  static const String noAccountYet = 'Pas encore de compte ?';
  static const String registerLink = 'S\'inscrire';

  // ===== Inscription (register) =====
  static const String registerTitle = 'Creer un compte';
  static const String registerSubtitle = 'Rejoignez Khidmatak en tant que client';
  static const String usernameRegisterHint = 'Choisissez un nom d\'utilisateur';
  static const String phone = 'Telephone';
  static const String phoneHint = '22 XX XX XX (8 chiffres)';
  static const String passwordRegisterHint = 'Minimum 8 caracteres';
  static const String passwordConfirm = 'Confirmer le mot de passe';
  static const String passwordConfirmHint = 'Retapez votre mot de passe';
  static const String registerButton = 'Creer mon compte';
  static const String alreadyAccount = 'Deja un compte ?';
  static const String loginLink = 'Se connecter';

// ===== Statuts (memes valeurs que le backend) =====
// EN_ATTENTE / CONFIRMEE / TERMINEE / ANNULEE
// DISPONIBLE / INDISPONIBLE
// VIREMENT / ESPECES
// VALIDE / REFUSE
}