import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_strings.dart';
import '../../models/reservation_model.dart';
import '../../providers/reservation_provider.dart';
import '../../services/travailleur_service.dart';
import '../../services/recu_service.dart';
import '../../widgets/badge_statut.dart';
import '../paiements/paiement_screen.dart';
import '../evaluations/evaluation_screen.dart';

/// Page "Mes reservations", identique a mes_reservations.html.
/// Affiche les reservations du client avec, selon le statut :
/// - EN_ATTENTE : bouton payer (si pas paye) ou "paiement envoye", + annuler.
/// - CONFIRMEE  : message confirme (contact via notifications) + recu.
/// - TERMINEE   : message + "Donner mon avis" (ou note donnee) + recu.
/// - ANNULEE    : message annulee.
class MesReservationsScreen extends StatefulWidget {
  const MesReservationsScreen({super.key});

  @override
  State<MesReservationsScreen> createState() => _MesReservationsScreenState();
}

class _MesReservationsScreenState extends State<MesReservationsScreen> {
  final TravailleurService _travailleurService = TravailleurService();
  final RecuService _recuService = RecuService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReservationProvider>().chargerMesReservations();
    });
  }

  /// Telecharge et ouvre le recu PDF du paiement.
  Future<void> _telechargerRecu(int paiementId) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      await _recuService.telechargerEtOuvrirRecu(paiementId);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  /// Demande confirmation puis annule la reservation.
  Future<void> _confirmerAnnulation(int reservationId) async {
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Annuler la reservation'),
        content: const Text(
            'Etes-vous sur de vouloir annuler cette reservation ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Oui, annuler',
                style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );

    if (confirme != true) return;
    if (!mounted) return;

    final provider = context.read<ReservationProvider>();
    final succes = await provider.annulerReservation(reservationId);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(succes
            ? 'Reservation annulee.'
            : (provider.listeError ?? AppStrings.error)),
        backgroundColor: succes ? AppColors.success : AppColors.danger,
      ),
    );
  }

  /// Ouvre l'ecran de paiement. On recupere d'abord le montant
  /// (frais bureau) du service via l'API des services du travailleur.
  Future<void> _allerAuPaiement(ReservationModel r) async {
    // On capture le provider avant les await (bonne pratique).
    final reservationProvider = context.read<ReservationProvider>();

    // On affiche un petit indicateur pendant la recuperation du montant
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final services =
      await _travailleurService.getServicesTravailleur(r.travailleur);
      // On cherche le service de cette reservation pour connaitre son prix
      final ts = services.firstWhere((e) => e.service.id == r.service);
      final montant = ts.service.prixService;

      if (!mounted) return;
      Navigator.of(context).pop(); // ferme l'indicateur

      // On ouvre l'ecran de paiement
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PaiementScreen(reservation: r, montant: montant),
        ),
      );

      // Au retour, on recharge la liste (le paiement a pu changer l'etat)
      reservationProvider.chargerMesReservations();
    } catch (e) {
      if (!mounted) return;
      Navigator.of(context).pop(); // ferme l'indicateur
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible d\'ouvrir le paiement : '
              '${e.toString().replaceFirst('Exception: ', '')}'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReservationProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mes reservations')),
      body: RefreshIndicator(
        onRefresh: () => provider.chargerMesReservations(),
        color: AppColors.primary,
        child: _corps(provider),
      ),
    );
  }

  Widget _corps(ReservationProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.listeError != null) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceXl),
            child: Column(
              children: [
                const Icon(Icons.error_outline,
                    size: 48, color: AppColors.danger),
                const SizedBox(height: AppDimensions.spaceMd),
                Text(provider.listeError!,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall),
                const SizedBox(height: AppDimensions.spaceMd),
                ElevatedButton(
                  onPressed: () => provider.chargerMesReservations(),
                  child: const Text(AppStrings.retry),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (provider.reservations.isEmpty) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.space2xl),
            child: Column(
              children: [
                const Icon(Icons.list_alt,
                    size: 48, color: AppColors.textLight),
                const SizedBox(height: AppDimensions.spaceMd),
                Text('Aucune reservation', style: AppTextStyles.h4),
                const SizedBox(height: AppDimensions.spaceXs),
                Text(
                  'Vous n\'avez pas encore reserve de travailleur.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      itemCount: provider.reservations.length,
      itemBuilder: (context, index) {
        return _carteReservation(provider.reservations[index]);
      },
    );
  }

  /// Une carte de reservation (selon le statut).
  Widget _carteReservation(ReservationModel r) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceMd),
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // En-tete : travailleur + service + badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.travailleurNom, style: AppTextStyles.h4),
                    const SizedBox(height: AppDimensions.spaceXs),
                    Row(
                      children: [
                        const Icon(Icons.handyman_outlined,
                            size: 14, color: AppColors.textSecondary),
                        const SizedBox(width: AppDimensions.spaceXs),
                        Text(r.serviceNom, style: AppTextStyles.bodySmall),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSm),
              BadgeStatut(statut: r.statut),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSm),

          // Date
          Row(
            children: [
              const Icon(Icons.calendar_today,
                  size: 14, color: AppColors.textSecondary),
              const SizedBox(width: AppDimensions.spaceXs),
              Text(_formaterDate(r.date), style: AppTextStyles.caption),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceMd),

          // Contenu selon le statut
          ..._contenuSelonStatut(r),
        ],
      ),
    );
  }

  /// Le contenu (boutons/messages) selon le statut de la reservation.
  List<Widget> _contenuSelonStatut(ReservationModel r) {
    switch (r.statut) {
      case 'EN_ATTENTE':
        return [
          // Si paiement deja envoye : message. Sinon : bouton payer.
          if (r.aPaiement)
            _bandeau(
              couleurBg: AppColors.warningBg,
              couleurText: AppColors.warningText,
              icone: Icons.access_time,
              texte: 'Paiement envoye - En attente de validation par l\'agent',
            )
          else
            _boutonPrincipal(
              icone: Icons.credit_card,
              texte: 'Finaliser le paiement',
              onTap: () => _allerAuPaiement(r),
            ),
          const SizedBox(height: AppDimensions.spaceSm),
          // Bouton annuler (toujours pour EN_ATTENTE)
          _boutonSecondaireDanger(
            icone: Icons.close,
            texte: 'Annuler la reservation',
            onTap: () => _confirmerAnnulation(r.id),
          ),
        ];

      case 'CONFIRMEE':
        return [
          _bandeau(
            couleurBg: AppColors.successBg,
            couleurText: AppColors.successText,
            icone: Icons.check_circle,
            texte: 'Confirmee - Le contact du travailleur vous a ete envoye '
                'dans vos notifications.',
          ),
          // Bouton de telechargement du recu (paiement valide)
          if (r.paiementId != null) ...[
            const SizedBox(height: AppDimensions.spaceSm),
            _boutonRecu(r.paiementId!),
          ],
        ];

      case 'TERMINEE':
        return [
          _bandeau(
            couleurBg: AppColors.successBg,
            couleurText: AppColors.successText,
            icone: Icons.check_circle,
            texte: 'Service termine avec succes',
          ),
          // Bouton de telechargement du recu (paiement valide)
          if (r.paiementId != null) ...[
            const SizedBox(height: AppDimensions.spaceSm),
            _boutonRecu(r.paiementId!),
          ],
          const SizedBox(height: AppDimensions.spaceSm),
          if (r.aEvaluation)
            _bandeau(
              couleurBg: AppColors.successBg,
              couleurText: AppColors.successText,
              icone: Icons.star,
              texte: 'Vous avez evalue : ${r.noteEvaluation}/7',
            )
          else
            _boutonPrincipal(
              icone: Icons.star,
              texte: 'Donner mon avis',
              onTap: () async {
                // On capture le provider avant l'await (bonne pratique).
                final reservationProvider =
                context.read<ReservationProvider>();
                // Ouvre l'ecran d'evaluation. Au retour avec succes (true),
                // on recharge la liste pour afficher la note.
                final resultat = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => EvaluationScreen(reservation: r),
                  ),
                );
                if (resultat == true) {
                  reservationProvider.chargerMesReservations();
                }
              },
            ),
        ];

      case 'ANNULEE':
        return [
          _bandeau(
            couleurBg: AppColors.dangerBg,
            couleurText: AppColors.dangerText,
            icone: Icons.cancel,
            texte: 'Reservation annulee',
          ),
        ];

      default:
        return [];
    }
  }

  // ===== Widgets utilitaires =====

  /// Un bandeau d'information colore (statut).
  Widget _bandeau({
    required Color couleurBg,
    required Color couleurText,
    required IconData icone,
    required String texte,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: couleurBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 18, color: couleurText),
          const SizedBox(width: AppDimensions.spaceSm),
          Expanded(
            child: Text(
              texte,
              style: AppTextStyles.bodySmall.copyWith(color: couleurText),
            ),
          ),
        ],
      ),
    );
  }

  /// Bouton principal (vert, pleine largeur).
  Widget _boutonPrincipal({
    required IconData icone,
    required String texte,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceMd),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icone, size: 18),
            const SizedBox(width: AppDimensions.spaceSm),
            Text(texte, style: AppTextStyles.button),
          ],
        ),
      ),
    );
  }

  /// Bouton secondaire danger (annuler).
  Widget _boutonSecondaireDanger({
    required IconData icone,
    required String texte,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceMd),
          side: const BorderSide(color: AppColors.danger),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icone, size: 18, color: AppColors.danger),
            const SizedBox(width: AppDimensions.spaceSm),
            Text(texte,
                style: AppTextStyles.button.copyWith(color: AppColors.danger)),
          ],
        ),
      ),
    );
  }

  /// Bouton "Telecharger le recu" (vert, contour).
  Widget _boutonRecu(int paiementId) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: () => _telechargerRecu(paiementId),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceMd),
          side: const BorderSide(color: AppColors.primary),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.picture_as_pdf, size: 18, color: AppColors.primary),
            const SizedBox(width: AppDimensions.spaceSm),
            Text('Telecharger le recu (PDF)',
                style: AppTextStyles.button.copyWith(color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  /// Formate une date ISO en "d/m/Y H:i".
  String _formaterDate(String dateIso) {
    try {
      final d = DateTime.parse(dateIso).toLocal();
      final jour = d.day.toString().padLeft(2, '0');
      final mois = d.month.toString().padLeft(2, '0');
      final heure = d.hour.toString().padLeft(2, '0');
      final minute = d.minute.toString().padLeft(2, '0');
      return '$jour/$mois/${d.year} $heure:$minute';
    } catch (_) {
      return dateIso;
    }
  }
}