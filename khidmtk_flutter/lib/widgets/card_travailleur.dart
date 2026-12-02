import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';
import '../core/app_text_styles.dart';
import '../models/travailleur_model.dart';
import 'badge_statut.dart';

/// Carte d'un travailleur dans la liste, identique au site
/// (card_travailleur.html).
/// Affiche : nom + badge statut, nationalite, chips des services,
/// etoiles (1 a 7) + nombre d'avis.
/// Au clic : ouvrira la page de details (etape 8).
class CardTravailleur extends StatelessWidget {
  final TravailleurModel travailleur;
  final VoidCallback onTap;

  const CardTravailleur({
    super.key,
    required this.travailleur,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: AppDimensions.spaceMd),
        padding: const EdgeInsets.all(AppDimensions.spaceMd),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ===== En-tete : nom + badge statut =====
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    travailleur.nom,
                    style: AppTextStyles.h4,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceSm),
                BadgeStatut(statut: travailleur.statut),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceSm),

            // ===== Nationalite (avec icone globe) =====
            Row(
              children: [
                const Icon(Icons.public,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: AppDimensions.spaceXs),
                Text(
                  travailleur.nationalite,
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),

            // ===== Chips des services =====
            if (travailleur.servicesList.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.spaceSm),
              Wrap(
                spacing: AppDimensions.spaceXs,
                runSpacing: AppDimensions.spaceXs,
                children: travailleur.servicesList
                    .map((service) => _chip(service))
                    .toList(),
              ),
            ],

            const SizedBox(height: AppDimensions.spaceSm),

            // ===== Notation : etoiles + nombre d'avis =====
            _rating(),
          ],
        ),
      ),
    );
  }

  /// Un chip (etiquette) pour un service.
  Widget _chip(String texte) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceSm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgMain,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Text(
        texte,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  /// Affiche les etoiles (sur 7) et le nombre d'avis,
  /// ou "Pas encore d'avis" si aucun avis publie.
  Widget _rating() {
    if (travailleur.nombreAvis > 0 && travailleur.noteMoyenne != null) {
      final note = travailleur.noteMoyenne!;
      return Row(
        children: [
          // 7 etoiles (sable), remplies selon la note
          Row(
            children: List.generate(7, (index) {
              final remplie = (index + 1) <= note.round();
              return Icon(
                remplie ? Icons.star : Icons.star_border,
                size: 16,
                color: AppColors.secondary,
              );
            }),
          ),
          const SizedBox(width: AppDimensions.spaceXs),
          Text(
            '(${travailleur.nombreAvis} avis)',
            style: AppTextStyles.caption,
          ),
        ],
      );
    } else {
      return Text(
        'Pas encore d\'avis',
        style: AppTextStyles.caption,
      );
    }
  }
}