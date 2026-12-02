import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_constants_paiement.dart';
import '../../models/reservation_model.dart';
import '../../models/paiement_model.dart';
import '../main/main_navigation.dart';

/// Ecran de confirmation apres envoi du paiement.
/// Identique a paiement_envoye.html : contenu different selon la methode.
class PaiementEnvoyeScreen extends StatelessWidget {
  final ReservationModel reservation;
  final PaiementModel paiement;

  const PaiementEnvoyeScreen({
    super.key,
    required this.reservation,
    required this.paiement,
  });

  bool get _estVirement => paiement.methode == PaiementInfos.methodeVirement;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_estVirement ? 'Paiement envoye' : 'Reservation enregistree'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.spaceLg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  const Icon(Icons.check_circle,
                      size: 72, color: AppColors.success),
                  const SizedBox(height: AppDimensions.spaceMd),
                  Text(
                    _estVirement
                        ? 'Paiement envoye !'
                        : 'Reservation enregistree !',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h2,
                  ),
                  const SizedBox(height: AppDimensions.spaceXs),
                  Text(
                    _estVirement
                        ? 'Votre paiement est en cours de verification par notre agent'
                        : 'Le travailleur a ete reserve pour vous',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: AppDimensions.spaceLg),

                  // Resume
                  _carteResume(),
                  const SizedBox(height: AppDimensions.spaceLg),

                  // Contenu selon methode
                  if (_estVirement) _etapesVirement() else _avertissementEspeces(),
                  const SizedBox(height: AppDimensions.spaceLg),

                  // Retour accueil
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
          const Divider(height: AppDimensions.spaceLg),
          _ligne('Methode',
              _estVirement ? 'Virement bancaire' : 'Especes au bureau'),
          const Divider(height: AppDimensions.spaceLg),
          _ligne('Montant', '${paiement.montant.toStringAsFixed(0)} MRU'),
        ],
      ),
    );
  }

  Widget _ligne(String label, String valeur) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTextStyles.bodySmall),
        Flexible(
          child: Text(valeur,
              textAlign: TextAlign.right,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }

  // Etapes pour VIREMENT
  Widget _etapesVirement() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Prochaines etapes',
              style: AppTextStyles.h4.copyWith(color: AppColors.infoText)),
          const SizedBox(height: AppDimensions.spaceSm),
          _etape(Icons.search, 'Notre agent verifie votre paiement'),
          _etape(Icons.notifications_outlined,
              'Vous recevrez une notification de validation'),
          _etape(Icons.phone_outlined,
              'Le contact du travailleur vous sera transmis'),
        ],
      ),
    );
  }

  Widget _etape(IconData icone, String texte) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimensions.spaceSm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 18, color: AppColors.infoText),
          const SizedBox(width: AppDimensions.spaceSm),
          Expanded(
            child: Text(texte,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.infoText)),
          ),
        ],
      ),
    );
  }

  // Avertissement pour ESPECES
  Widget _avertissementEspeces() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.warningBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.warning_amber_rounded,
                  size: 20, color: AppColors.warningText),
              const SizedBox(width: AppDimensions.spaceSm),
              Expanded(
                child: Text('Important - Paiement en especes',
                    style: AppTextStyles.h4
                        .copyWith(color: AppColors.warningText)),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          Text(
            'Le travailleur a ete reserve pour vous pendant 24 heures. '
                'Vous devez vous presenter au bureau Khidmatak pour effectuer '
                'le paiement en especes.\n'
                'Apres ce delai, votre reservation sera annulee et le travailleur '
                'redeviendra disponible pour d\'autres clients.',
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.warningText),
          ),
        ],
      ),
    );
  }
}