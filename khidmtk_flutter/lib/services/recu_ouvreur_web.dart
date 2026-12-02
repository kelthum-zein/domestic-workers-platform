// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:typed_data';
import 'dart:html' as html;

/// Implementation WEB (Chrome).
/// Cree un lien de telechargement a partir des octets du PDF
/// et l'ouvre dans un nouvel onglet du navigateur.
Future<void> ouvrirRecuPdf(Uint8List octets, String nomFichier) async {
  // 1. Creer un "blob" PDF a partir des octets.
  final blob = html.Blob([octets], 'application/pdf');

  // 2. Creer une URL temporaire pour ce blob.
  final url = html.Url.createObjectUrlFromBlob(blob);

  // 3. Ouvrir le PDF dans un nouvel onglet.
  html.window.open(url, '_blank');

  // 4. Liberer l'URL apres un court delai (nettoyage).
  await Future.delayed(const Duration(seconds: 1));
  html.Url.revokeObjectUrl(url);
}