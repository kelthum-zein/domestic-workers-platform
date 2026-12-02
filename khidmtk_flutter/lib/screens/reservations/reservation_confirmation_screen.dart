import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../models/reservation_model.dart';
import '../main/main_navigation.dart';
import '../paiements/paiement_screen.dart';

/// Ecran de confirmation apres une reservation reussie.
/// Identique a reservation_confirmation.html :
/// icone succes + resume + avertissement 24h + 2 boutons.
class ReservationConfirmationScreen extends StatelessWidget {
  final ReservationModel reservation;
  final double montant; // frais bureau, transmis pour le paiement

  const ReservationConfirmationScreen({
    super.key,
    required this.reservation,
    required this.montant,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservation confirmee'),
        automaticallyImplyLeading: false, // pas de fleche retour
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.spaceLg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icone succes
                  const Icon(Icons.check_circle,
                      size: 72, color: AppColors.success),
                  const SizedBox(height: AppDimensions.spaceMd),
                  Text('Reservation effectuee !',
                      textAlign: TextAlign.center, style: AppTextStyles.h2),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Text(
                    'Votre demande a ete enregistree avec succes',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),

                  // Resume (travailleur + service)
                  _carteResume(),
                  const SizedBox(height: AppDimensions.spaceLg),

                  // Avertissement 24h
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.spaceMd),
                    decoration: BoxDecoration(
                      color: AppColors.infoBg,
                      borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMd),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline,
                            size: 18, color: AppColors.infoText),
                        const SizedBox(width: AppDimensions.spaceSm),
                        Expanded(
                          child: Text(
                            'Pour finaliser votre reservation, vous devez payer '
                                'les frais bureau. Vous pouvez payer maintenant ou '
                                'plus tard depuis la page Mes reservations.\n'
                                'Attention : si le paiement n\'est pas effectue dans '
                                'un delai de 24 heures, la reservation sera annulee '
                                'par l\'agence.',
                            style: AppTextStyles.caption
                                .copyWith(color: AppColors.infoText),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),

                  // Bouton "Payer maintenant"
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => PaiementScreen(
                            reservation: reservation,
                            montant: montant,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppDimensions.spaceMd),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.credit_card, size: 20),
                        const SizedBox(width: AppDimensions.spaceSm),
                        Text('Payer maintenant', style: AppTextStyles.button),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spaceSm),

                  // Bouton "Retour a l'accueil"
                  OutlinedButton(
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                            builder: (_) => const MainNavigation()),
                            (route) => false,
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          vertical: AppDimensions.spaceMd),
                      side: const BorderSide(color: AppColors.borderMedium),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.home_outlined,
                            size: 20, color: AppColors.textPrimary),
                        const SizedBox(width: AppDimensions.spaceSm),
                        Text('Retour a l\'accueil',
                            style: AppTextStyles.button
                                .copyWith(color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _carteResume() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          _ligne('Travailleur', reservation.travailleurNom),
          const Divider(height: AppDimensions.spaceLg),
          _ligne('Service', reservation.serviceNom),
        ],
      ),
    );
  }

  Widget _ligne(String label, String valeur) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySmall),
        Text(valeur,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}