import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Les espacements et les rayons de bordure, identiques au site web.
/// La base est 4, et on construit le reste dessus.
/// Espacements intermediaires, adaptes au mobile.
class AppDimensions {
  AppDimensions._();

  // ===== Espacements (Spacing) — intermediaires =====
  static const double spaceXs = 3.5;
  static const double spaceSm = 7.0;
  static const double spaceMd = 13.0;
  static const double spaceLg = 20.0;
  static const double spaceXl = 27.0;
  static const double space2xl = 40.0;
  static const double space3xl = 54.0;
  // Espacements intermediaires (pour un controle plus fin)
  static const double space2sm = 10.0;
  static const double space2md = 17.0;

  // ===== Rayons de bordure (Border Radius) =====
  static const double radiusSm = 4.0;
  static const double radiusMd = 8.0;
  static const double radiusLg = 12.0;
  static const double radiusXl = 16.0;
  // Rayons plus grands (cartes premium, sections hero, modernes)
  static const double radius2xl = 20.0;
  static const double radius3xl = 28.0;
  static const double radiusFull = 9999.0;

  // ===== Ombres pretes a l'emploi (Box Shadows) =====
  // Ombre douce pour les cartes standards.
  static List<BoxShadow> get shadowCard => [
    BoxShadow(
      color: AppColors.shadowSoft,
      blurRadius: 16,
      offset: const Offset(0, 4),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: AppColors.shadowNeutral,
      blurRadius: 6,
      offset: const Offset(0, 2),
      spreadRadius: 0,
    ),
  ];

  // Ombre plus marquee pour les elements importants (cartes premium, hero).
  static List<BoxShadow> get shadowElevated => [
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: 24,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: AppColors.shadowNeutral,
      blurRadius: 8,
      offset: const Offset(0, 2),
      spreadRadius: 0,
    ),
  ];

  // Ombre legere pour les boutons.
  static List<BoxShadow> get shadowButton => [
    BoxShadow(
      color: AppColors.shadowMedium,
      blurRadius: 12,
      offset: const Offset(0, 4),
      spreadRadius: 0,
    ),
  ];

  // Ombre tres subtile (petits elements : chips, badges).
  static List<BoxShadow> get shadowSubtle => [
    BoxShadow(
      color: AppColors.shadowNeutral,
      blurRadius: 8,
      offset: const Offset(0, 2),
      spreadRadius: 0,
    ),
  ];
}