import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../main/main_navigation.dart';

/// Ecran de demarrage (splash) avec message de bienvenue.
/// Tente une connexion automatique en arriere-plan, puis attend que
/// l'utilisateur appuie sur "Continuer" pour aller vers MainNavigation
/// (connecte OU visiteur).
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Tente une connexion automatique en arriere-plan (sans bloquer l'ecran).
    _tenterConnexionAuto();
  }

  Future<void> _tenterConnexionAuto() async {
    final authProvider = context.read<AuthProvider>();
    // Si un token valide existe, l'utilisateur sera deja connecte
    // quand il appuiera sur "Continuer".
    await authProvider.tryAutoLogin();
  }

  /// Va vers l'application (connecte ou visiteur) au clic sur "Continuer".
  void _continuer() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainNavigation()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceXl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ===== Logo =====
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  child: Image.asset(
                    'assets/images/logo.png',
                    height: 120,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.spaceXl),

              // ===== Message de bienvenue =====
              Text(
                'Bienvenue sur Khidmatak',
                textAlign: TextAlign.center,
                style: AppTextStyles.h1.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: AppDimensions.spaceMd),
              Text(
                'La plateforme qui vous met en relation avec des '
                    'travailleurs domestiques qualifies et de confiance '
                    'a Nouakchott.',
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppDimensions.space2xl),

              // ===== Bouton Continuer =====
              ElevatedButton(
                onPressed: _continuer,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.spaceMd),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Continuer', style: AppTextStyles.button),
                    const SizedBox(width: AppDimensions.spaceSm),
                    const Icon(Icons.arrow_forward, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}