/// Informations bancaires pour le paiement par virement.
/// Valeurs reprises telles quelles depuis paiement.html du site.
class PaiementInfos {
  PaiementInfos._();

  // Numero a utiliser pour le virement
  static const String numeroVirement = '30 50 80 25';

  // Applications acceptees pour le virement
  static const List<String> applications = [
    'Bankily',
    'Masrivi',
    'Sedad',
    'BimBank',
    'Click',
    'Amanty',
  ];

  // Methodes de paiement (memes valeurs que le backend)
  static const String methodeVirement = 'VIREMENT';
  static const String methodeEspeces = 'ESPECES';
}