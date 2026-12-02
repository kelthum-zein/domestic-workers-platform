import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_strings.dart';
import '../../models/travailleur_model.dart';
import '../../models/travailleur_service_model.dart';
import '../../providers/details_provider.dart';
import '../../providers/reservation_provider.dart';
import 'reservation_confirmation_screen.dart';

/// Ecran de creation d'une reservation, identique a reservation_nouvelle.html.
/// Le client choisit un service parmi ceux du travailleur, puis confirme.
class ReservationNouvelleScreen extends StatefulWidget {
  final TravailleurModel travailleur;

  const ReservationNouvelleScreen({super.key, required this.travailleur});

  @override
  State<ReservationNouvelleScreen> createState() =>
      _ReservationNouvelleScreenState();
}

class _ReservationNouvelleScreenState extends State<ReservationNouvelleScreen> {
  // Service choisi (id du service). null tant que rien n'est choisi.
  int? _serviceIdChoisi;

  @override
  void initState() {
    super.initState();
    // On charge les services du travailleur (pour les afficher avec 2 prix).
    // On reutilise DetailsProvider qui sait deja charger ces donnees.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DetailsProvider>().charger(widget.travailleur.id);
    });
  }

  /// Confirme la reservation via ReservationProvider.
  Future<void> _confirmer() async {
    if (_serviceIdChoisi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez choisir un service.')),
      );
      return;
    }

    final reservationProvider = context.read<ReservationProvider>();
    final succes = await reservationProvider.creerReservation(
      travailleurId: widget.travailleur.id,
      serviceId: _serviceIdChoisi!,
    );

    if (!mounted) return;

    if (succes) {
      final reservation = reservationProvider.derniereReservation!;

      // On recupere le montant (frais bureau) du service choisi.
      final detailsProvider = context.read<DetailsProvider>();
      final serviceChoisi = detailsProvider.services.firstWhere(
            (ts) => ts.service.id == _serviceIdChoisi,
      );
      final montant = serviceChoisi.service.prixService;

      // On va vers la page de confirmation (en remplacant cette page).
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => ReservationConfirmationScreen(
            reservation: reservation,
            montant: montant,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(reservationProvider.errorMessage ?? AppStrings.error),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailsProvider = context.watch<DetailsProvider>();
    final reservationProvider = context.watch<ReservationProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle reservation')),
      body: _corps(detailsProvider),
      // Bouton de confirmation en bas (toujours visible)
      bottomNavigationBar: _barreConfirmation(reservationProvider),
    );
  }

  Widget _corps(DetailsProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceXl),
          child: Text(
            provider.errorMessage!,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall,
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ===== Travailleur selectionne =====
          _carte(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _titreSection(Icons.person_outline, 'Travailleur selectionne'),
                const SizedBox(height: AppDimensions.spaceMd),
                _infoLigne('Nom :', widget.travailleur.nom),
                if (widget.travailleur.nationalite.trim().isNotEmpty) ...[
                  const SizedBox(height: AppDimensions.spaceXs),
                  _infoLigne('Nationalite :', widget.travailleur.nationalite),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spaceLg),

          // ===== Choix du service =====
          _carte(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _titreSection(Icons.handyman_outlined, 'Choisissez le service'),
                const SizedBox(height: AppDimensions.spaceMd),

                // Banner info frais bureau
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
                          'Vous payez uniquement les frais bureau. '
                              'Le tarif du travailleur est indicatif et a negocier '
                              'directement avec lui.',
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.infoText),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceMd),

                // Liste des services (radio)
                ...provider.services.map((ts) => _optionService(ts)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Une option de service (radio) avec 2 prix.
  Widget _optionService(TravailleurServiceModel ts) {
    final choisi = _serviceIdChoisi == ts.service.id;

    return GestureDetector(
      onTap: () => setState(() => _serviceIdChoisi = ts.service.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppDimensions.spaceMd),
        padding: const EdgeInsets.all(AppDimensions.spaceMd),
        decoration: BoxDecoration(
          color: choisi ? AppColors.primaryBg : AppColors.bgMain,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(
            color: choisi ? AppColors.primary : AppColors.borderLight,
            width: choisi ? 2 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Indicateur radio
            Icon(
              choisi ? Icons.radio_button_checked : Icons.radio_button_off,
              color: choisi ? AppColors.primary : AppColors.textLight,
              size: 22,
            ),
            const SizedBox(width: AppDimensions.spaceSm),
            // Contenu
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ts.service.nom, style: AppTextStyles.h4),
                  if (ts.service.description.trim().isNotEmpty) ...[
                    const SizedBox(height: AppDimensions.spaceXs),
                    Text(ts.service.description,
                        style: AppTextStyles.bodySmall),
                  ],
                  const SizedBox(height: AppDimensions.spaceMd),
                  _ligneePrix(
                    icone: Icons.info_outline,
                    label: 'Tarif indicatif',
                    valeur: '~${ts.prixMoyen?.toStringAsFixed(0) ?? '—'} MRU',
                    couleurValeur: AppColors.textSecondary,
                  ),
                  const SizedBox(height: AppDimensions.spaceXs),
                  _ligneePrix(
                    icone: Icons.account_balance_wallet_outlined,
                    label: 'Frais bureau (a payer)',
                    valeur: '${ts.service.prixService.toStringAsFixed(0)} MRU',
                    couleurValeur: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// La barre du bas avec le bouton "Confirmer la reservation".
  Widget _barreConfirmation(ReservationProvider provider) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceLg),
        child: ElevatedButton(
          onPressed: provider.isCreating ? null : _confirmer,
          style: ElevatedButton.styleFrom(
            padding:
            const EdgeInsets.symmetric(vertical: AppDimensions.spaceMd),
          ),
          child: provider.isCreating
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
              const Icon(Icons.check, size: 20),
              const SizedBox(width: AppDimensions.spaceSm),
              Text('Confirmer la reservation',
                  style: AppTextStyles.button),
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

  Widget _infoLigne(String label, String valeur) {
    return Row(
      children: [
        Text(label,
            style: AppTextStyles.bodySmall
                .copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(width: AppDimensions.spaceXs),
        Expanded(child: Text(valeur, style: AppTextStyles.bodySmall)),
      ],
    );
  }

  Widget _ligneePrix({
    required IconData icone,
    required String label,
    required String valeur,
    required Color couleurValeur,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(icone, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: AppDimensions.spaceXs),
            Text(label, style: AppTextStyles.bodySmall),
          ],
        ),
        Text(
          valeur,
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w700,
            color: couleurValeur,
          ),
        ),
      ],
    );
  }
}