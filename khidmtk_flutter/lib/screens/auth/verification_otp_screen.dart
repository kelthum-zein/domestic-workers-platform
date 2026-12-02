import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_text_field.dart';
import '../main/main_navigation.dart';

/// Ecran de saisie du code OTP envoye par SMS apres l'inscription.
/// Si le code est valide : le compte est active et l'utilisateur est connecte.
class VerificationOtpScreen extends StatefulWidget {
  final String phone;

  const VerificationOtpScreen({super.key, required this.phone});

  @override
  State<VerificationOtpScreen> createState() => _VerificationOtpScreenState();
}

class _VerificationOtpScreenState extends State<VerificationOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  /// Verifie le code OTP saisi.
  Future<void> _verifier() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final succes = await authProvider.verifierOtp(
      phone: widget.phone,
      code: _codeController.text.trim(),
    );

    if (!mounted) return;

    if (succes) {
      // Compte verifie et connecte : on va vers l'ecran principal.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainNavigation()),
            (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? 'Code invalide.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  /// Renvoie un nouveau code OTP.
  Future<void> _renvoyer() async {
    final authProvider = context.read<AuthProvider>();
    final succes = await authProvider.renvoyerOtp(phone: widget.phone);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(succes
            ? 'Un nouveau code a ete envoye.'
            : (authProvider.errorMessage ?? 'Erreur lors de l\'envoi.')),
        backgroundColor: succes ? AppColors.primary : AppColors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verification'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.spaceLg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.spaceLg),
                decoration: BoxDecoration(
                  color: AppColors.bgCard,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ===== Icone =====
                      const Icon(
                        Icons.sms_outlined,
                        size: 64,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: AppDimensions.spaceMd),

                      // ===== Titre =====
                      Text(
                        'Verification du telephone',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.h2,
                      ),
                      const SizedBox(height: AppDimensions.spaceXs),

                      // ===== Sous-titre avec le numero =====
                      Text(
                        'Un code de verification a ete envoye au numero ${widget.phone}. '
                            'Veuillez le saisir ci-dessous.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall,
                      ),
                      const SizedBox(height: AppDimensions.spaceXl),

                      // ===== Champ code =====
                      AppTextField(
                        label: 'Code de verification',
                        hint: 'Entrez le code recu',
                        controller: _codeController,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.pin_outlined,
                        maxLength: 6,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Le code est obligatoire.';
                          }
                          if (value.trim().length < 4) {
                            return 'Code invalide.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppDimensions.spaceLg),

                      // ===== Bouton verifier =====
                      ElevatedButton(
                        onPressed: isLoading ? null : _verifier,
                        child: isLoading
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textWhite,
                          ),
                        )
                            : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check_circle_outline, size: 20),
                            const SizedBox(width: AppDimensions.spaceSm),
                            const Text('Verifier'),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spaceMd),

                      // ===== Lien renvoyer le code =====
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Code non recu ? ',
                            style: AppTextStyles.bodySmall,
                          ),
                          GestureDetector(
                            onTap: isLoading ? null : _renvoyer,
                            child: Text(
                              'Renvoyer',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}