import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';

/// Page "A propos", identique a apropos.html.
/// Affiche : logo + description + cartes de contact + mentions legales.
class AproposScreen extends StatelessWidget {
  const AproposScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('A propos')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ===== Hero : logo + nom + version =====
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: AppDimensions.space2xl,
                horizontal: AppDimensions.spaceLg,
              ),
              color: AppColors.primaryBg,
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius:
                    BorderRadius.circular(AppDimensions.radiusLg),
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 90,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),
                  Text('Khidmatak', style: AppTextStyles.h1),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Text('Version 1.0',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(AppDimensions.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===== A propos de nous =====
                  Text('A propos de nous', style: AppTextStyles.h2),
                  const SizedBox(height: AppDimensions.spaceMd),
                  _carte(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Khidmatak est une plateforme mauritanienne qui met '
                              'en relation les familles de Nouakchott avec des '
                              'travailleurs domestiques qualifies et de confiance.',
                          style: AppTextStyles.body,
                        ),
                        const SizedBox(height: AppDimensions.spaceMd),
                        Text(
                          'Notre objectif est de faciliter la recherche d\'un '
                              'travailleur adapte a vos besoins, tout en '
                              'garantissant la transparence et la securite pour '
                              'les deux parties.',
                          style: AppTextStyles.body,
                        ),
                        const SizedBox(height: AppDimensions.spaceMd),
                        Text(
                          'Que vous ayez besoin d\'aide pour le menage, la '
                              'cuisine, ou d\'autres taches domestiques, Khidmatak '
                              'vous offre une selection de professionnels verifies '
                              'et fiables.',
                          style: AppTextStyles.body,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceXl),

                  // ===== Contactez-nous =====
                  Text('Contactez-nous', style: AppTextStyles.h2),
                  const SizedBox(height: AppDimensions.spaceMd),

                  _carteContact(
                    icone: Icons.location_on_outlined,
                    titre: 'Adresse',
                    lignes: const ['Nouakchott, Mauritanie'],
                    note: 'Contactez-nous par telephone pour connaitre '
                        'l\'emplacement exact de notre bureau.',
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),

                  _carteContact(
                    icone: Icons.phone_outlined,
                    titre: 'Telephone',
                    lignes: const ['+222 30 50 80 25'],
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),

                  _carteContact(
                    icone: Icons.email_outlined,
                    titre: 'Email',
                    lignes: const ['contact@khidmatak.mr'],
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),

                  _carteContact(
                    icone: Icons.access_time,
                    titre: 'Horaires',
                    lignes: const ['Lundi - Samedi', '8h - 18h'],
                  ),
                  const SizedBox(height: AppDimensions.spaceXl),

                  // ===== Mentions legales =====
                  Center(
                    child: Text(
                      '© 2026 Khidmatak. Tous droits reserves.',
                      style: AppTextStyles.caption,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===== utilitaires =====

  Widget _carte({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: child,
    );
  }

  /// Une carte de contact : icone + titre + lignes + note optionnelle.
  Widget _carteContact({
    required IconData icone,
    required String titre,
    required List<String> lignes,
    String? note,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icone dans un cercle
          Container(
            padding: const EdgeInsets.all(AppDimensions.spaceMd),
            decoration: BoxDecoration(
              color: AppColors.primaryBg,
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            ),
            child: Icon(icone, color: AppColors.primary, size: 22),
          ),
          const SizedBox(height: AppDimensions.spaceMd),
          Text(titre, style: AppTextStyles.h4),
          const SizedBox(height: AppDimensions.spaceXs),
          ...lignes.map((l) => Text(l, style: AppTextStyles.body)),
          if (note != null) ...[
            const SizedBox(height: AppDimensions.spaceSm),
            Text(note,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textSecondary)),
          ],
        ],
      ),
    );
  }
}