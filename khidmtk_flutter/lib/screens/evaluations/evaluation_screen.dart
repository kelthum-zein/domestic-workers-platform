import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_strings.dart';
import '../../models/reservation_model.dart';
import '../../providers/evaluation_provider.dart';

/// Ecran d'evaluation d'un travailleur, identique a evaluation.html.
/// Note de 1 a 7 etoiles (obligatoire) + commentaire (optionnel).
class EvaluationScreen extends StatefulWidget {
  final ReservationModel reservation;

  const EvaluationScreen({super.key, required this.reservation});

  @override
  State<EvaluationScreen> createState() => _EvaluationScreenState();
}

class _EvaluationScreenState extends State<EvaluationScreen> {
  // Note choisie (0 = aucune note choisie pour l'instant)
  int _note = 0;
  final _commentaireController = TextEditingController();

  // Libelles des notes (comme les "title" du site)
  static const Map<int, String> _libelles = {
    1: 'Tres mauvais',
    2: 'Mauvais',
    3: 'Passable',
    4: 'Moyen',
    5: 'Bon',
    6: 'Tres bon',
    7: 'Excellent',
  };

  @override
  void dispose() {
    _commentaireController.dispose();
    super.dispose();
  }

  /// Envoie l'evaluation via EvaluationProvider.
  Future<void> _envoyer() async {
    if (_note < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez choisir une note.')),
      );
      return;
    }

    final provider = context.read<EvaluationProvider>();
    final succes = await provider.envoyerEvaluation(
      reservationId: widget.reservation.id,
      note: _note,
      commentaire: _commentaireController.text,
    );

    if (!mounted) return;

    if (succes) {
      // On revient a "Mes reservations" avec un signal de succes (true),
      // pour que la liste se recharge et affiche la note.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Merci pour votre evaluation !'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? AppStrings.error),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<EvaluationProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Donner mon avis')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ===== Travailleur evalue =====
            _carte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _titreSection(Icons.person_outline, 'Travailleur evalue'),
                  const SizedBox(height: AppDimensions.spaceMd),
                  _ligneResume('Travailleur', widget.reservation.travailleurNom),
                  const SizedBox(height: AppDimensions.spaceXs),
                  _ligneResume('Service', widget.reservation.serviceNom),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spaceLg),

            // ===== Votre note =====
            _carte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _titreSection(Icons.star_outline, 'Votre note'),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Text(
                    'Notez la qualite du service de 1 (tres mauvais) a 7 (excellent)',
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: AppDimensions.spaceMd),

                  // Les 7 etoiles
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(7, (index) {
                      final valeur = index + 1;
                      final remplie = valeur <= _note;
                      return IconButton(
                        onPressed: () => setState(() => _note = valeur),
                        icon: Icon(
                          remplie ? Icons.star : Icons.star_border,
                          color: AppColors.secondary,
                          size: 36,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                      );
                    }),
                  ),

                  // Libelle de la note choisie
                  if (_note >= 1) ...[
                    const SizedBox(height: AppDimensions.spaceSm),
                    Center(
                      child: Text(
                        '${_libelles[_note]} ($_note/7)',
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spaceLg),

            // ===== Commentaire =====
            _carte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _titreSection(Icons.comment_outlined, 'Commentaire'),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Row(
                    children: [
                      Text('Decrivez votre experience ',
                          style: AppTextStyles.bodySmall),
                      Text('(optionnel)',
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.textLight)),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceSm),
                  TextField(
                    controller: _commentaireController,
                    maxLines: 5,
                    maxLength: 1000,
                    decoration: const InputDecoration(
                      hintText:
                      'Partagez votre experience avec ce travailleur...',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spaceLg),

            // ===== Bouton envoyer =====
            ElevatedButton(
              onPressed: provider.isSending ? null : _envoyer,
              style: ElevatedButton.styleFrom(
                padding:
                const EdgeInsets.symmetric(vertical: AppDimensions.spaceMd),
              ),
              child: provider.isSending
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
                  const Icon(Icons.send, size: 20),
                  const SizedBox(width: AppDimensions.spaceSm),
                  Text('Envoyer mon evaluation',
                      style: AppTextStyles.button),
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

  Widget _titreSection(IconData icone, String texte) {
    return Row(
      children: [
        Icon(icone, size: 20, color: AppColors.primary),
        const SizedBox(width: AppDimensions.spaceSm),
        Text(texte, style: AppTextStyles.h3),
      ],
    );
  }

  Widget _ligneResume(String label, String valeur) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySmall),
        Flexible(
          child: Text(
            valeur,
            textAlign: TextAlign.right,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}