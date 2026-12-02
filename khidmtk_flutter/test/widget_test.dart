// Test par defaut du projet.
// On verifie simplement que l'application demarre sans erreur.

import 'package:flutter_test/flutter_test.dart';

import 'package:khidmtk_app/main.dart';

void main() {
  testWidgets('L\'application demarre correctement', (WidgetTester tester) async {
    // On construit l'application
    await tester.pumpWidget(const KhidmatakApp());

    // On verifie qu'elle s'affiche sans planter
    expect(find.byType(KhidmatakApp), findsOneWidget);
  });
}