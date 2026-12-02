import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_strings.dart';
import '../../models/travailleur_model.dart';
import '../../models/travailleur_service_model.dart';
import '../../models/evaluation_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/details_provider.dart';
import '../../widgets/badge_statut.dart';
import '../auth/login_screen.dart';
import '../reservations/reservation_nouvelle_screen.dart';

/// Page de details d'un travailleur, identique a details_travailleur.html.
/// Sections : en-tete (nom + statut + nationalite + langues),
/// experience, services proposes (2 prix), evaluations, bouton reserver.
/// Pour le visiteur (non connecte), le bouton devient
/// "Connectez-vous pour reserver" et mene a la page de connexion.
class DetailsTravailleurScreen extends StatefulWidget {
  final int travailleurId;
  final String travailleurNom; // pour afficher le titre pendant le chargement

  const DetailsTravailleurScreen({
    super.key,
    required this.travailleurId,
    required this.travailleurNom,
  });

  @override
  State<DetailsTravailleurScreen> createState() =>
      _DetailsTravailleurScreenState();
}

class _DetailsTravailleurScreenState extends State<DetailsTravailleurScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DetailsProvider>().charger(widget.travailleurId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DetailsProvider>();

    return Scaffold(
      appBar: AppBar(
        // Bouton retour automatique (fleche) + nom du travailleur
        title: Text(widget.travailleurNom),
      ),
      body: _corps(provider),
    );
  }

  Widget _corps(DetailsProvider provider) {
    // Chargement
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Erreur
    if (provider.errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceXl),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline,
                  size: 48, color: AppColors.danger),
              const SizedBox(height: AppDimensions.spaceMd),
              Text(
                provider.errorMessage!,
                textAlign: TextAlign.center,
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppDimensions.spaceMd),
              ElevatedButton(
                onPressed: () => provider.charger(widget.travailleurId),
                child: const Text(AppStrings.retry),
              ),
            ],
          ),
        ),
      );
    }

    final travailleur = provider.travailleur;
    if (travailleur == null) {
      return const SizedBox.shrink();
    }

    // Contenu principal
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _enTete(travailleur),
          if (travailleur.experience.trim().isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spaceLg),
            _sectionExperience(travailleur),
          ],
          if (provider.services.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spaceLg),
            _sectionServices(provider.services),
          ],
          const SizedBox(height: AppDimensions.spaceLg),
          _sectionEvaluations(travailleur, provider.evaluations),
          const SizedBox(height: AppDimensions.spaceLg),
          _boutonReserver(travailleur),
          const SizedBox(height: AppDimensions.spaceLg),
        ],
      ),
    );
  }

  // ===== Carte d'en-tete : nom + statut + nationalite + langues =====
  Widget _enTete(TravailleurModel t) {
    return _carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(t.nom, style: AppTextStyles.h2)),
              const SizedBox(width: AppDimensions.spaceSm),
              BadgeStatut(statut: t.statut),
            ],
          ),
          if (t.nationalite.trim().isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spaceMd),
            Row(
              children: [
                const Icon(Icons.public,
                    size: 18, color: AppColors.textSecondary),
                const SizedBox(width: AppDimensions.spaceXs),
                Text('Nationalite : ',
                    style: AppTextStyles.bodySmall
                        .copyWith(fontWeight: FontWeight.w700)),
                Text(t.nationalite, style: AppTextStyles.bodySmall),
              ],
            ),
          ],
          if (t.languesList.isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spaceMd),
            Row(
              children: [
                const Icon(Icons.language,
                    size: 18, color: AppColors.textSecondary),
                const SizedBox(width: AppDimensions.spaceXs),
                Text('Langues :',
                    style: AppTextStyles.bodySmall
                        .copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceSm),
            Wrap(
              spacing: AppDimensions.spaceXs,
              runSpacing: AppDimensions.spaceXs,
              children: t.languesList.map((l) => _chip(l)).toList(),
            ),
          ],
        ],
      ),
    );
  }

  // ===== Section Experience =====
  Widget _sectionExperience(TravailleurModel t) {
    return _carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titreSection(Icons.work_outline, 'Experience'),
          const SizedBox(height: AppDimensions.spaceMd),
          Text(t.experience, style: AppTextStyles.body),
        ],
      ),
    );
  }

  // ===== Section Services proposes (2 prix) =====
  Widget _sectionServices(List<TravailleurServiceModel> services) {
    return _carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titreSection(Icons.handyman_outlined, 'Services proposes'),
          const SizedBox(height: AppDimensions.spaceMd),

          // Banner d'information (frais bureau)
          Container(
            padding: const EdgeInsets.all(AppDimensions.spaceMd),
            decoration: BoxDecoration(
              color: AppColors.infoBg,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.info_outline,
                    size: 18, color: AppColors.infoText),
                const SizedBox(width: AppDimensions.spaceSm),
                Expanded(
                  child: Text(
                    'Vous payez uniquement les frais bureau a Khidmatak. '
                        'Le tarif du travailleur est indicatif, exprime par mois, '
                        'et a negocier directement avec lui apres reception de son contact.',
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.infoText),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMd),

          // Liste des services
          ...services.map((ts) => _itemService(ts)),
        ],
      ),
    );
  }

  Widget _itemService(TravailleurServiceModel ts) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceMd),
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.bgMain,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nom du service
          Text(ts.service.nom, style: AppTextStyles.h4),
          if (ts.service.description.trim().isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spaceXs),
            Text(ts.service.description, style: AppTextStyles.bodySmall),
          ],
          const SizedBox(height: AppDimensions.spaceMd),

          // Tarif indicatif (mensuel)
          _ligneePrix(
            icone: Icons.info_outline,
            label: 'Tarif indicatif (mensuel)',
            valeur: '~${ts.prixMoyen?.toStringAsFixed(0) ?? '—'} MRU / mois',
            couleurValeur: AppColors.textSecondary,
          ),
          const SizedBox(height: AppDimensions.spaceXs),
          // Frais bureau
          _ligneePrix(
            icone: Icons.account_balance_wallet_outlined,
            label: 'Frais bureau',
            valeur: '${ts.service.prixService.toStringAsFixed(0)} MRU',
            couleurValeur: AppColors.primary,
          ),
        ],
      ),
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

  // ===== Section Evaluations =====
  Widget _sectionEvaluations(
      TravailleurModel t, List<EvaluationModel> evaluations) {
    return _carte(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _titreSection(Icons.star_outline, 'Evaluations'),
          const SizedBox(height: AppDimensions.spaceMd),

          if (t.nombreAvis > 0 && t.noteMoyenne != null) ...[
            // Resume : grosse note + etoiles + "Base sur N avis"
            Row(
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: t.noteMoyenne!.toStringAsFixed(1),
                        style: AppTextStyles.h1
                            .copyWith(color: AppColors.textPrimary),
                      ),
                      TextSpan(
                        text: ' / 7',
                        style: AppTextStyles.body
                            .copyWith(color: AppColors.textLight),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceLg),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _etoiles(t.noteMoyenne!.round()),
                    const SizedBox(height: AppDimensions.spaceXs),
                    Text('Base sur ${t.nombreAvis} avis',
                        style: AppTextStyles.caption),
                  ],
                ),
              ],
            ),

            // Liste des avis recents
            if (evaluations.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.spaceLg),
              Text('Avis recents', style: AppTextStyles.h4),
              const SizedBox(height: AppDimensions.spaceSm),
              ...evaluations.map((e) => _itemAvis(e)),
            ],
          ] else
            Text(
              'Ce travailleur n\'a pas encore recu d\'evaluations.',
              style: AppTextStyles.bodySmall,
            ),
        ],
      ),
    );
  }

  Widget _itemAvis(EvaluationModel e) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceMd),
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.bgMain,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _etoiles(e.note),
              Text(_formaterDate(e.dateCreation),
                  style: AppTextStyles.caption),
            ],
          ),
          if (e.commentaire != null && e.commentaire!.trim().isNotEmpty) ...[
            const SizedBox(height: AppDimensions.spaceSm),
            Text(e.commentaire!, style: AppTextStyles.bodySmall),
          ],
          const SizedBox(height: AppDimensions.spaceXs),
          Text('— ${e.clientUsername}',
              style: AppTextStyles.caption
                  .copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  // ===== Bouton Reserver =====
  Widget _boutonReserver(TravailleurModel t) {
    final disponible = t.statut == 'DISPONIBLE';
    final estConnecte = context.watch<AuthProvider>().isAuthenticated;

    // Travailleur indisponible : bouton desactive (prioritaire).
    if (!disponible) {
      return ElevatedButton(
        onPressed: null,
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceMd),
          backgroundColor: AppColors.borderMedium,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.block, size: 20),
            const SizedBox(width: AppDimensions.spaceSm),
            Text('Travailleur indisponible', style: AppTextStyles.button),
          ],
        ),
      );
    }

    // Visiteur (non connecte) : bouton "Connectez-vous pour reserver".
    if (!estConnecte) {
      return ElevatedButton(
        onPressed: () {
          // Va vers la page de connexion.
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceMd),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.login, size: 20),
            const SizedBox(width: AppDimensions.spaceSm),
            Text('Connectez-vous pour reserver',
                style: AppTextStyles.button),
          ],
        ),
      );
    }

    // Connecte + disponible : bouton "Reserver maintenant".
    return ElevatedButton(
      onPressed: () {
        // Ouvre l'ecran de creation de reservation.
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ReservationNouvelleScreen(travailleur: t),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: AppDimensions.spaceMd),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.event_available, size: 20),
          const SizedBox(width: AppDimensions.spaceSm),
          Text('Reserver maintenant', style: AppTextStyles.button),
        ],
      ),
    );
  }

  // ===== Widgets utilitaires =====

  /// Une carte blanche avec bordure (comme .card du site).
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

  /// Titre de section avec icone.
  Widget _titreSection(IconData icone, String texte) {
    return Row(
      children: [
        Icon(icone, size: 20, color: AppColors.primary),
        const SizedBox(width: AppDimensions.spaceSm),
        Text(texte, style: AppTextStyles.h3),
      ],
    );
  }

  /// Un chip (etiquette) pour langue.
  Widget _chip(String texte) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceSm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgMain,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Text(
        texte,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }

  /// Rangee d'etoiles (sur 7) selon une note.
  Widget _etoiles(int note) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(7, (index) {
        final remplie = (index + 1) <= note;
        return Icon(
          remplie ? Icons.star : Icons.star_border,
          size: 16,
          color: AppColors.secondary,
        );
      }),
    );
  }

  /// Formate une date ISO (ex: "2026-06-24T...") en "d/m/Y".
  /// Si le format est inconnu, on renvoie la chaine telle quelle.
  String _formaterDate(String dateIso) {
    try {
      final d = DateTime.parse(dateIso);
      final jour = d.day.toString().padLeft(2, '0');
      final mois = d.month.toString().padLeft(2, '0');
      return '$jour/$mois/${d.year}';
    } catch (_) {
      return dateIso;
    }
  }
}