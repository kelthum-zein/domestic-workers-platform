import 'package:flutter/material.dart';

/// Toutes les couleurs de l'application, identiques au site web (variables.css).
/// Regroupees ici pour les reutiliser dans tous les ecrans.
class AppColors {
  AppColors._(); // Empeche l'instanciation de cette classe

  // ===== Vert principal (Primaire - Vert Foret) =====
  static const Color primary = Color(0xFF166534);
  static const Color primaryHover = Color(0xFF15803D);
  static const Color primaryLight = Color(0xFF22C55E);
  static const Color primaryBg = Color(0xFFF0FDF4);
  // Vert plus fonce (pour les degrades et le hero)
  static const Color primaryDark = Color(0xFF14532D);

  // ===== Secondaire (Sable) =====
  // Utilise pour les boutons CTA et les etoiles
  static const Color secondary = Color(0xFFD97706);
  static const Color secondaryHover = Color(0xFFB45309);
  static const Color secondaryLight = Color(0xFFFBBF24);
  static const Color secondaryBg = Color(0xFFFFFBEB);

  // ===== Arriere-plans =====
  static const Color bgMain = Color(0xFFFEFCE8); // creme
  static const Color bgCard = Color(0xFFFFFFFF); // blanc
  static const Color bgSidebar = Color(0xFF14532D); // vert fonce
  // Creme legerement plus profond (pour creer du contraste entre sections)
  static const Color bgCreamDeep = Color(0xFFFAF7E0);

  // ===== Textes =====
  static const Color textPrimary = Color(0xFF1C1917);
  static const Color textSecondary = Color(0xFF78716C);
  static const Color textLight = Color(0xFFA8A29E);
  static const Color textWhite = Color(0xFFFFFFFF);

  // ===== Statuts (Status) =====
  static const Color success = Color(0xFF16A34A);
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color successText = Color(0xFF166534);

  static const Color warning = Color(0xFFEA580C);
  static const Color warningBg = Color(0xFFFED7AA);
  static const Color warningText = Color(0xFFC2410C);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFEE2E2);
  static const Color dangerText = Color(0xFF991B1B);

  static const Color info = Color(0xFF0891B2);
  static const Color infoBg = Color(0xFFCFFAFE);
  static const Color infoText = Color(0xFF155E75);

  // ===== Bordures (Borders) =====
  static const Color borderLight = Color(0xFFE7E5E4);
  static const Color borderMedium = Color(0xFFD6D3D1);
  static const Color borderDark = Color(0xFFA8A29E);

  // ===== Ombres (Shadows) - vertes et tres douces =====
  // Ombre douce pour les cartes (vert tres transparent, pas du noir).
  static Color shadowSoft = const Color(0xFF166534).withValues(alpha: 0.08);
  // Ombre un peu plus marquee pour les elements importants / CTA.
  static Color shadowMedium = const Color(0xFF166534).withValues(alpha: 0.16);
  // Ombre neutre tres legere (pour les petits elements).
  static Color shadowNeutral = const Color(0xFF1C1917).withValues(alpha: 0.06);

  // ===== Degrades (Gradients) - uniquement avec le vert existant =====
  // Degrade principal (hero, en-tetes, boutons premium).
  static const LinearGradient gradientPrimary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );

  // Degrade vert plus clair vers le vert principal (cartes accent).
  static const LinearGradient gradientGreenSoft = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryHover, primary],
  );

  // Degrade creme (fond des sections hero claires).
  static const LinearGradient gradientCream = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgMain, bgCreamDeep],
  );
}