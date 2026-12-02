import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';

/// Implementation MOBILE / DESKTOP (emulateur, telephone).
/// Enregistre le PDF dans le dossier temporaire, puis l'ouvre
/// avec le lecteur PDF du systeme.
Future<void> ouvrirRecuPdf(Uint8List octets, String nomFichier) async {
  // 1. Ecrire les octets dans un fichier temporaire.
  final dir = await getTemporaryDirectory();
  final chemin = '${dir.path}/$nomFichier';
  final fichier = File(chemin);
  await fichier.writeAsBytes(octets);

  // 2. Ouvrir le fichier avec le lecteur PDF.
  final resultat = await OpenFilex.open(chemin);

  if (resultat.type != ResultType.done) {
    throw Exception(
      'Impossible d\'ouvrir le recu. Verifiez qu\'une application '
          'de lecture PDF est installee.',
    );
  }
}