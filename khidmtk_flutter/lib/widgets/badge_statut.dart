import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../core/app_dimensions.dart';

/// Badge de statut, identique au site (badge_statut.html).
/// Couleurs selon le statut :
/// - success (vert)   : DISPONIBLE / CONFIRMEE / VALIDE / TERMINEE
/// - warning (orange) : EN_ATTENTE / RESERVE
/// - danger  (rouge)  : ANNULEE / REFUSE / INDISPONIBLE
class BadgeStatut extends StatelessWidget {
  final String statut;

  const BadgeStatut({super.key, required this.statut});

  @override
  Widget build(BuildContext context) {
    final couleurs = _couleursPourStatut(statut);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceSm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: couleurs.bg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Text(
        statut,
        style: TextStyle(
          color: couleurs.text,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  /// Retourne les couleurs (fond + texte) selon le statut.
  _CouleursBadge _couleursPourStatut(String statut) {
    switch (statut) {
      case 'DISPONIBLE':
      case 'CONFIRMEE':
      case 'VALIDE':
      case 'TERMINEE':
        return _CouleursBadge(AppColors.successBg, AppColors.successText);
      case 'EN_ATTENTE':
      case 'RESERVE':
        return _CouleursBadge(AppColors.warningBg, AppColors.warningText);
      case 'ANNULEE':
      case 'REFUSE':
      case 'INDISPONIBLE':
        return _CouleursBadge(AppColors.dangerBg, AppColors.dangerText);
      default:
        return _CouleursBadge(AppColors.infoBg, AppColors.infoText);
    }
  }
}

/// Petite classe interne pour regrouper les deux couleurs d'un badge.
class _CouleursBadge {
  final Color bg;
  final Color text;
  _CouleursBadge(this.bg, this.text);
}