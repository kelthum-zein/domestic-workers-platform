import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_strings.dart';
import '../../models/service_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/travailleur_provider.dart';
import '../../widgets/card_travailleur.dart';
import '../auth/login_screen.dart';
import '../auth/register_screen.dart';
import '../details/details_travailleur_screen.dart';

/// Page d'accueil : liste des travailleurs disponibles avec
/// recherche par nom et filtres (service, langue, nationalite).
/// Identique a accueil.html du site.
/// Pour le visiteur (non connecte), une barre en haut affiche
/// "Se connecter" et "S'inscrire" (comme le site).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // On lance le chargement initial apres le premier rendu
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TravailleurProvider>().chargerInitial();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TravailleurProvider>();
    final estConnecte = context.watch<AuthProvider>().isAuthenticated;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => provider.rafraichir(),
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppDimensions.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ===== Barre visiteur (Se connecter / S'inscrire) =====
                // Visible uniquement si l'utilisateur n'est PAS connecte.
                if (!estConnecte) _barreVisiteur(),

                // ===== HERO =====
                const SizedBox(height: AppDimensions.spaceMd),
                Text(
                  AppStrings.appName,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.h1.copyWith(color: AppColors.primary),
                ),
                const SizedBox(height: AppDimensions.spaceXs),
                Text(
                  'Trouvez le travailleur ideal',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceLg),

                // ===== Barre de recherche =====
                TextField(
                  controller: _searchController,
                  onChanged: (value) => provider.rechercher(value),
                  decoration: InputDecoration(
                    hintText: 'Rechercher par nom...',
                    prefixIcon: const Icon(Icons.search,
                        color: AppColors.textLight),
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceLg),

                // ===== Filtres =====
                _carteFiltres(provider),
                const SizedBox(height: AppDimensions.spaceLg),

                // ===== Compteur de resultats =====
                if (!provider.isLoading && provider.total > 0)
                  Padding(
                    padding:
                    const EdgeInsets.only(bottom: AppDimensions.spaceMd),
                    child: RichText(
                      text: TextSpan(
                        style: AppTextStyles.bodySmall,
                        children: [
                          TextSpan(
                            text: '${provider.total} ',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextSpan(
                            text: provider.total > 1
                                ? 'travailleurs disponibles'
                                : 'travailleur disponible',
                          ),
                        ],
                      ),
                    ),
                  ),

                // ===== Contenu : chargement / erreur / liste / vide =====
                _contenu(provider),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Barre du haut pour le visiteur : boutons Se connecter / S'inscrire.
  Widget _barreVisiteur() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Se connecter (bouton contour)
        OutlinedButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            );
          },
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceMd,
              vertical: AppDimensions.spaceSm,
            ),
            side: const BorderSide(color: AppColors.borderMedium),
          ),
          child: Text('Se connecter',
              style: AppTextStyles.bodySmall
                  .copyWith(color: AppColors.textPrimary)),
        ),
        const SizedBox(width: AppDimensions.spaceSm),
        // S'inscrire (bouton plein)
        ElevatedButton(
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RegisterScreen()),
            );
          },
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceMd,
              vertical: AppDimensions.spaceSm,
            ),
          ),
          child: Text('S\'inscrire', style: AppTextStyles.bodySmall
              .copyWith(color: AppColors.textWhite)),
        ),
      ],
    );
  }

  /// La carte des filtres (service chips + langue + nationalite).
  Widget _carteFiltres(TravailleurProvider provider) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ----- Type de service (chips) -----
          Text(
            'Type de service',
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSm),
          // Barre horizontale defilante (au lieu de Wrap qui descend en dessous)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Chip "Tous"
                _chipService(
                  label: 'Tous',
                  actif: provider.serviceFilterId == null,
                  onTap: () => provider.filtrerParService(null),
                ),
                const SizedBox(width: AppDimensions.spaceSm),
                // Un chip par service
                ...provider.services.map((ServiceModel s) {
                  return Padding(
                    padding:
                    const EdgeInsets.only(right: AppDimensions.spaceSm),
                    child: _chipService(
                      label: s.nom,
                      actif: provider.serviceFilterId == s.id,
                      onTap: () => provider.filtrerParService(s.id),
                    ),
                  );
                }),
              ],
            ),
          ),

          const Divider(height: AppDimensions.spaceLg * 2),

          // ----- Langue + Nationalite -----
          Row(
            children: [
              // Langue
              Expanded(
                child: _dropdown(
                  label: 'Langue',
                  valeur: provider.langueFilter,
                  hint: 'Toutes les langues',
                  options: provider.languesDisponibles,
                  onChanged: (val) => provider.filtrerParLangue(val),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceMd),
              // Nationalite
              Expanded(
                child: _dropdown(
                  label: 'Nationalite',
                  valeur: provider.nationaliteFilter,
                  hint: 'Toutes',
                  options: provider.nationalitesDisponibles,
                  onChanged: (val) => provider.filtrerParNationalite(val),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Un chip de service (actif/inactif).
  Widget _chipService({
    required String label,
    required bool actif,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: actif ? AppColors.primary : AppColors.bgMain,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          border: Border.all(
            color: actif ? AppColors.primary : AppColors.borderLight,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: actif ? AppColors.textWhite : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  /// Un menu deroulant (dropdown) pour langue / nationalite.
  /// La valeur null correspond a l'option "tout" (hint).
  Widget _dropdown({
    required String label,
    required String? valeur,
    required String hint,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceXs),
        DropdownButtonFormField<String?>(
          initialValue: valeur,
          isExpanded: true,
          hint: Text(hint, style: AppTextStyles.bodySmall),
          decoration: const InputDecoration(
            contentPadding: EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceSm,
              vertical: AppDimensions.spaceSm,
            ),
          ),
          items: [
            // Option "tout" (null)
            DropdownMenuItem<String?>(
              value: null,
              child: Text(hint, style: AppTextStyles.bodySmall),
            ),
            // Les options reelles
            ...options.map((opt) {
              return DropdownMenuItem<String?>(
                value: opt,
                child: Text(opt, style: AppTextStyles.bodySmall),
              );
            }),
          ],
          onChanged: onChanged,
        ),
      ],
    );
  }

  /// Le contenu principal : chargement, erreur, liste ou etat vide.
  Widget _contenu(TravailleurProvider provider) {
    // Chargement
    if (provider.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppDimensions.space2xl),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // Erreur
    if (provider.errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(AppDimensions.spaceXl),
        child: Column(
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
              onPressed: () => provider.rafraichir(),
              child: const Text(AppStrings.retry),
            ),
          ],
        ),
      );
    }

    // Liste vide
    if (provider.travailleurs.isEmpty) {
      // Si un service est selectionne : message specifique au service.
      // Sinon : message general.
      final bool serviceChoisi = provider.serviceFilterId != null;
      final String titre = serviceChoisi
          ? 'Aucun travailleur ne propose ce service pour le moment.'
          : 'Aucun travailleur trouve';

      return Padding(
        padding: const EdgeInsets.all(AppDimensions.space2xl),
        child: Column(
          children: [
            const Icon(Icons.search_off,
                size: 48, color: AppColors.textLight),
            const SizedBox(height: AppDimensions.spaceMd),
            Text(
              titre,
              textAlign: TextAlign.center,
              style: AppTextStyles.h4,
            ),
            const SizedBox(height: AppDimensions.spaceXs),
            Text(
              'Essayez de modifier vos filtres de recherche.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
      );
    }

    // Liste des travailleurs
    return Column(
      children: provider.travailleurs.map((travailleur) {
        return CardTravailleur(
          travailleur: travailleur,
          onTap: () {
            // Ouvre la page de details du travailleur.
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => DetailsTravailleurScreen(
                  travailleurId: travailleur.id,
                  travailleurNom: travailleur.nom,
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }
}