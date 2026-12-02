import 'dart:typed_data';

/// Implementation par defaut (jamais utilisee reellement).
/// Sert uniquement de "secours" pour les imports conditionnels.
/// Sur web on utilise recu_ouvreur_web.dart, sur mobile
/// recu_ouvreur_io.dart.
Future<void> ouvrirRecuPdf(Uint8List octets, String nomFichier) async {
  throw UnsupportedError(
    'La plateforme actuelle n\'est pas supportee pour ouvrir le recu.',
  );
}