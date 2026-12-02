import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_text_field.dart';
import 'verification_otp_screen.dart';

/// Ecran d'inscription : username + phone + password + confirmation.
/// Identique au formulaire d'inscription du site web (register.html).
/// Regles (memes que le site/backend) :
/// - phone : exactement 8 chiffres commencant par 2, 3 ou 4
/// - password : au moins 8 caracteres
/// - role : toujours CLIENT (gere automatiquement par le service)
/// Apres l'inscription, le compte n'est pas encore verifie : on envoie
/// un code OTP et on va vers l'ecran de verification.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /// Tente l'inscription via AuthProvider.
  /// En cas de succes, le backend a envoye un code OTP : on va vers
  /// l'ecran de verification (le compte n'est pas encore actif).
  Future<void> _sInscrire() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final phone = await authProvider.register(
      username: _usernameController.text.trim(),
      phone: _phoneController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (phone != null) {
      // Inscription reussie : un code OTP a ete envoye.
      // On va vers l'ecran de verification du code.
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => VerificationOtpScreen(phone: phone),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(authProvider.errorMessage ?? AppStrings.error),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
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
                      // ===== En-tete : logo + titre + sous-titre =====
                      ClipRRect(
                        borderRadius:
                        BorderRadius.circular(AppDimensions.radiusMd),
                        child: Image.asset(
                          'assets/images/logo.png',
                          height: 120,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spaceMd),
                      Text(
                        AppStrings.registerTitle,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.h2,
                      ),
                      const SizedBox(height: AppDimensions.spaceXs),
                      Text(
                        AppStrings.registerSubtitle,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall,
                      ),
                      const SizedBox(height: AppDimensions.spaceXl),

                      // ===== Champ username =====
                      AppTextField(
                        label: AppStrings.username,
                        hint: AppStrings.usernameRegisterHint,
                        controller: _usernameController,
                        prefixIcon: Icons.person_outline,
                        maxLength: 50,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Le nom d\'utilisateur est obligatoire.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppDimensions.spaceMd),

                      // ===== Champ phone =====
                      AppTextField(
                        label: AppStrings.phone,
                        hint: AppStrings.phoneHint,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        prefixIcon: Icons.phone_outlined,
                        maxLength: 8,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Le telephone est obligatoire.';
                          }
                          final phone = value.trim();
                          final regex = RegExp(r'^[234]\d{7}$');
                          if (!regex.hasMatch(phone)) {
                            return 'Numero invalide. 8 chiffres commencant par 2, 3 ou 4.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppDimensions.spaceMd),

                      // ===== Champ password =====
                      AppTextField(
                        label: AppStrings.password,
                        hint: AppStrings.passwordRegisterHint,
                        controller: _passwordController,
                        isPassword: true,
                        prefixIcon: Icons.lock_outline,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Le mot de passe est obligatoire.';
                          }
                          if (value.length < 8) {
                            return 'Le mot de passe doit contenir au moins 8 caracteres.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppDimensions.spaceMd),

                      // ===== Champ confirmation =====
                      AppTextField(
                        label: AppStrings.passwordConfirm,
                        hint: AppStrings.passwordConfirmHint,
                        controller: _confirmController,
                        isPassword: true,
                        prefixIcon: Icons.lock_outline,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez confirmer le mot de passe.';
                          }
                          if (value != _passwordController.text) {
                            return 'Les deux mots de passe ne correspondent pas.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppDimensions.spaceLg),

                      // ===== Bouton d'inscription =====
                      ElevatedButton(
                        onPressed: isLoading ? null : _sInscrire,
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
                            const Icon(Icons.person_add_alt_1, size: 20),
                            const SizedBox(width: AppDimensions.spaceSm),
                            Text(AppStrings.registerButton),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spaceMd),

                      // ===== Lien vers la connexion =====
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${AppStrings.alreadyAccount} ',
                            style: AppTextStyles.bodySmall,
                          ),
                          GestureDetector(
                            onTap: isLoading
                                ? null
                                : () => Navigator.of(context).pop(),
                            child: Text(
                              AppStrings.loginLink,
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