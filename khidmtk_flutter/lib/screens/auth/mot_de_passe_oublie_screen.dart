import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/app_text_field.dart';

/// Ecran "Mot de passe oublie" en 3 etapes successives :
/// 1. Saisie du telephone -> envoi du code OTP.
/// 2. Saisie du code -> verification.
/// 3. Saisie du nouveau mot de passe -> enregistrement.
class MotDePasseOublieScreen extends StatefulWidget {
  const MotDePasseOublieScreen({super.key});

  @override
  State<MotDePasseOublieScreen> createState() => _MotDePasseOublieScreenState();
}

class _MotDePasseOublieScreenState extends State<MotDePasseOublieScreen> {
  // Etape courante : 1 = telephone, 2 = code, 3 = nouveau mot de passe
  int _etape = 1;

  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  /// Etape 1 : envoyer le code au telephone.
  Future<void> _envoyerCode() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final succes = await authProvider.motDePasseOublie(
      phone: _phoneController.text.trim(),
    );

    if (!mounted) return;

    if (succes) {
      setState(() => _etape = 2);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Un code a ete envoye a votre telephone.'),
          backgroundColor: AppColors.primary,
        ),
      );
    } else {
      _afficherErreur(authProvider.errorMessage);
    }
  }

  /// Etape 2 : verifier le code.
  Future<void> _verifierCode() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final succes = await authProvider.verifierResetOtp(
      phone: _phoneController.text.trim(),
      code: _codeController.text.trim(),
    );

    if (!mounted) return;

    if (succes) {
      setState(() => _etape = 3);
    } else {
      _afficherErreur(authProvider.errorMessage);
    }
  }

  /// Etape 3 : enregistrer le nouveau mot de passe.
  Future<void> _enregistrerMotDePasse() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    final succes = await authProvider.nouveauMotDePasse(
      phone: _phoneController.text.trim(),
      code: _codeController.text.trim(),
      newPassword: _passwordController.text,
    );

    if (!mounted) return;

    if (succes) {
      // Reinitialisation reussie : on revient a l'ecran de connexion.
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
              'Mot de passe reinitialise. Vous pouvez vous connecter.'),
          backgroundColor: AppColors.primary,
        ),
      );
    } else {
      _afficherErreur(authProvider.errorMessage);
    }
  }

  void _afficherErreur(String? message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message ?? 'Une erreur est survenue.'),
        backgroundColor: AppColors.danger,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mot de passe oublie'),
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
                      Icon(
                        _iconeEtape(),
                        size: 64,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: AppDimensions.spaceMd),

                      // ===== Titre =====
                      Text(
                        _titreEtape(),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.h2,
                      ),
                      const SizedBox(height: AppDimensions.spaceXs),

                      // ===== Sous-titre =====
                      Text(
                        _sousTitreEtape(),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodySmall,
                      ),
                      const SizedBox(height: AppDimensions.spaceXl),

                      // ===== Contenu selon l'etape =====
                      ..._champsEtape(),

                      const SizedBox(height: AppDimensions.spaceLg),

                      // ===== Bouton principal =====
                      ElevatedButton(
                        onPressed: isLoading ? null : _actionEtape,
                        child: isLoading
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textWhite,
                          ),
                        )
                            : Text(_boutonEtape()),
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

  // ===== Helpers selon l'etape =====

  IconData _iconeEtape() {
    if (_etape == 1) return Icons.phone_outlined;
    if (_etape == 2) return Icons.sms_outlined;
    return Icons.lock_reset_outlined;
  }

  String _titreEtape() {
    if (_etape == 1) return 'Mot de passe oublie';
    if (_etape == 2) return 'Verification du code';
    return 'Nouveau mot de passe';
  }

  String _sousTitreEtape() {
    if (_etape == 1) {
      return 'Entrez votre numero de telephone pour recevoir un code.';
    }
    if (_etape == 2) {
      return 'Entrez le code envoye au ${_phoneController.text.trim()}.';
    }
    return 'Choisissez un nouveau mot de passe.';
  }

  String _boutonEtape() {
    if (_etape == 1) return 'Envoyer le code';
    if (_etape == 2) return 'Verifier';
    return 'Enregistrer';
  }

  void _actionEtape() {
    if (_etape == 1) {
      _envoyerCode();
    } else if (_etape == 2) {
      _verifierCode();
    } else {
      _enregistrerMotDePasse();
    }
  }

  List<Widget> _champsEtape() {
    if (_etape == 1) {
      return [
        AppTextField(
          label: 'Telephone',
          hint: 'Ex: 22001234',
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          prefixIcon: Icons.phone_outlined,
          maxLength: 8,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Le telephone est obligatoire.';
            }
            final regex = RegExp(r'^[234]\d{7}$');
            if (!regex.hasMatch(value.trim())) {
              return 'Numero invalide. 8 chiffres commencant par 2, 3 ou 4.';
            }
            return null;
          },
        ),
      ];
    }

    if (_etape == 2) {
      return [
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
      ];
    }

    // Etape 3 : nouveau mot de passe + confirmation
    return [
      AppTextField(
        label: 'Nouveau mot de passe',
        hint: 'Au moins 6 caracteres',
        controller: _passwordController,
        isPassword: true,
        prefixIcon: Icons.lock_outline,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return 'Le mot de passe est obligatoire.';
          }
          if (value.length < 6) {
            return 'Le mot de passe doit contenir au moins 6 caracteres.';
          }
          return null;
        },
      ),
      const SizedBox(height: AppDimensions.spaceMd),
      AppTextField(
        label: 'Confirmer le mot de passe',
        hint: 'Repetez le mot de passe',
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
    ];
  }
}