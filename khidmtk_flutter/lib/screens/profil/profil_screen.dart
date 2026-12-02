import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_text_field.dart';
import '../auth/login_screen.dart';

/// Page "Mon profil", identique a profil.html.
/// - Informations personnelles : username + phone (obligatoires).
/// - Changer le mot de passe : optionnel (actuel + nouveau + confirmation).
/// - Bouton enregistrer + bouton se deconnecter.
class ProfilScreen extends StatefulWidget {
  const ProfilScreen({super.key});

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // On pre-remplit les champs avec les infos actuelles de l'utilisateur.
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _usernameController.text = user.username;
      _phoneController.text = user.phone ?? '';
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  /// Enregistre les modifications via AuthProvider.updateProfile.
  Future<void> _enregistrer() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();

    // Les champs de mot de passe ne sont envoyes que si l'utilisateur
    // veut changer son mot de passe (nouveau mot de passe rempli).
    final veutChangerMdp = _newPasswordController.text.isNotEmpty ||
        _confirmPasswordController.text.isNotEmpty ||
        _currentPasswordController.text.isNotEmpty;

    final succes = await authProvider.updateProfile(
      username: _usernameController.text.trim(),
      phone: _phoneController.text.trim(),
      currentPassword:
      veutChangerMdp ? _currentPasswordController.text : null,
      newPassword: veutChangerMdp ? _newPasswordController.text : null,
      confirmPassword:
      veutChangerMdp ? _confirmPasswordController.text : null,
    );

    if (!mounted) return;

    if (succes) {
      // On vide les champs de mot de passe apres succes.
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil mis a jour avec succes.'),
          backgroundColor: AppColors.success,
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

  /// Deconnexion : vide la session et revient a l'ecran de connexion.
  Future<void> _seDeconnecter() async {
    final authProvider = context.read<AuthProvider>();
    await authProvider.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isLoading = authProvider.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spaceLg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Modifier vos informations personnelles',
                  style: AppTextStyles.bodySmall),
              const SizedBox(height: AppDimensions.spaceLg),

              // ===== Informations personnelles =====
              _carte(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _titreSection(
                        Icons.person_outline, 'Informations personnelles'),
                    const SizedBox(height: AppDimensions.spaceMd),

                    AppTextField(
                      label: 'Nom d\'utilisateur *',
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

                    AppTextField(
                      label: 'Telephone (8 chiffres) *',
                      hint: '22XXXXXX',
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      prefixIcon: Icons.phone_outlined,
                      maxLength: 8,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Le telephone est obligatoire.';
                        }
                        final phone = value.trim();
                        if (!RegExp(r'^\d{8}$').hasMatch(phone)) {
                          return 'Le telephone doit contenir exactement 8 chiffres.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLg),

              // ===== Changer le mot de passe (optionnel) =====
              _carte(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.key_outlined,
                            size: 20, color: AppColors.primary),
                        const SizedBox(width: AppDimensions.spaceSm),
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text('Changer le mot de passe ',
                                  style: AppTextStyles.h3),
                              Text('(optionnel)',
                                  style: AppTextStyles.bodySmall
                                      .copyWith(color: AppColors.textLight)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppDimensions.spaceSm),
                    Text(
                      'Laissez les champs vides si vous ne voulez pas changer '
                          'votre mot de passe.',
                      style: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppDimensions.spaceMd),

                    AppTextField(
                      label: 'Mot de passe actuel',
                      hint: 'Requis uniquement pour changer le mot de passe',
                      controller: _currentPasswordController,
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                    ),
                    const SizedBox(height: AppDimensions.spaceMd),

                    AppTextField(
                      label: 'Nouveau mot de passe',
                      hint: 'Minimum 8 caracteres',
                      controller: _newPasswordController,
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                      validator: (value) {
                        // Valide seulement si l'utilisateur remplit ce champ.
                        if (value != null && value.isNotEmpty && value.length < 8) {
                          return 'Le nouveau mot de passe doit contenir au moins 8 caracteres.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppDimensions.spaceMd),

                    AppTextField(
                      label: 'Confirmer le nouveau mot de passe',
                      hint: 'Repetez le nouveau mot de passe',
                      controller: _confirmPasswordController,
                      isPassword: true,
                      prefixIcon: Icons.lock_outline,
                      validator: (value) {
                        // Doit correspondre au nouveau mot de passe (s'il existe).
                        if (_newPasswordController.text.isNotEmpty &&
                            value != _newPasswordController.text) {
                          return 'Les deux mots de passe ne correspondent pas.';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceLg),

              // ===== Bouton enregistrer =====
              ElevatedButton(
                onPressed: isLoading ? null : _enregistrer,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.spaceMd),
                ),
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
                    const Icon(Icons.save_outlined, size: 20),
                    const SizedBox(width: AppDimensions.spaceSm),
                    Text('Enregistrer les modifications',
                        style: AppTextStyles.button),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.spaceXl),

              const Divider(),
              const SizedBox(height: AppDimensions.spaceMd),

              // ===== Bouton se deconnecter =====
              OutlinedButton(
                onPressed: isLoading ? null : _seDeconnecter,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      vertical: AppDimensions.spaceMd),
                  side: const BorderSide(color: AppColors.danger),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.logout, size: 20, color: AppColors.danger),
                    const SizedBox(width: AppDimensions.spaceSm),
                    Text('Se deconnecter',
                        style: AppTextStyles.button
                            .copyWith(color: AppColors.danger)),
                  ],
                ),
              ),
            ],
          ),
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

  Widget _titreSection(IconData icone, String texte) {
    return Row(
      children: [
        Icon(icone, size: 20, color: AppColors.primary),
        const SizedBox(width: AppDimensions.spaceSm),
        Text(texte, style: AppTextStyles.h3),
      ],
    );
  }
}