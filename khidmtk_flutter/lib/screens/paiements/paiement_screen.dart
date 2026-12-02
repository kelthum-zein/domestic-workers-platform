import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_strings.dart';
import '../../core/app_constants_paiement.dart';
import '../../models/reservation_model.dart';
import '../../providers/paiement_provider.dart';
import 'paiement_envoye_screen.dart';

/// Ecran de paiement, identique a paiement.html.
/// Resume + montant + choix methode (VIREMENT / ESPECES) + champs dynamiques.
class PaiementScreen extends StatefulWidget {
  final ReservationModel reservation;
  final double montant; // frais bureau = service.prix_service

  const PaiementScreen({
    super.key,
    required this.reservation,
    required this.montant,
  });

  @override
  State<PaiementScreen> createState() => _PaiementScreenState();
}

class _PaiementScreenState extends State<PaiementScreen> {
  // Methode choisie : null tant que rien n'est choisi
  String? _methode;

  // Justificatif (image) choisi : octets + nom de fichier
  List<int>? _justificatifBytes;
  String? _justificatifNom;

  final ImagePicker _picker = ImagePicker();

  /// Ouvre la galerie pour choisir une image de justificatif.
  /// On lit les octets (bytes) pour que ca marche sur le Web (Chrome).
  Future<void> _choisirImage() async {
    final XFile? fichier =
    await _picker.pickImage(source: ImageSource.gallery);
    if (fichier == null) return;

    final bytes = await fichier.readAsBytes();
    setState(() {
      _justificatifBytes = bytes;
      _justificatifNom = fichier.name;
    });
  }

  /// Envoie le paiement via PaiementProvider.
  Future<void> _envoyer() async {
    // Verification : methode choisie
    if (_methode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez choisir une methode de paiement.')),
      );
      return;
    }

    // Verification : justificatif obligatoire pour VIREMENT
    if (_methode == PaiementInfos.methodeVirement &&
        _justificatifBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Le justificatif est obligatoire pour un virement.'),
        ),
      );
      return;
    }

    final provider = context.read<PaiementProvider>();
    final succes = await provider.envoyerPaiement(
      reservationId: widget.reservation.id,
      montant: widget.montant,
      methode: _methode!,
      justificatifBytes:
      _methode == PaiementInfos.methodeVirement ? _justificatifBytes : null,
      justificatifNom:
      _methode == PaiementInfos.methodeVirement ? _justificatifNom : null,
    );

    if (!mounted) return;

    if (succes) {
      final paiement = provider.dernierPaiement!;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PaiementEnvoyeScreen(
            reservation: widget.reservation,
            paiement: paiement,
          ),
        ),
      );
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
    final provider = context.watch<PaiementProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Paiement de la reservation')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ===== Resume + montant =====
            _carte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _titreSection(Icons.receipt_long, 'Resume'),
                  const SizedBox(height: AppDimensions.spaceMd),
                  _ligneResume('Travailleur', widget.reservation.travailleurNom),
                  const SizedBox(height: AppDimensions.spaceXs),
                  _ligneResume('Service', widget.reservation.serviceNom),
                  const SizedBox(height: AppDimensions.spaceMd),
                  const Divider(),
                  const SizedBox(height: AppDimensions.spaceSm),
                  // Montant a payer
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.account_balance_wallet_outlined,
                              size: 18, color: AppColors.primary),
                          const SizedBox(width: AppDimensions.spaceXs),
                          Text('Montant a payer (frais bureau)',
                              style: AppTextStyles.bodySmall),
                        ],
                      ),
                      Text(
                        '${widget.montant.toStringAsFixed(0)} MRU',
                        style: AppTextStyles.h4.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.spaceLg),

            // ===== Methode de paiement =====
            _carte(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _titreSection(Icons.swap_horiz, 'Methode de paiement'),
                  const SizedBox(height: AppDimensions.spaceMd),

                  // Option VIREMENT
                  _optionMethode(
                    valeur: PaiementInfos.methodeVirement,
                    icone: Icons.smartphone,
                    titre: 'Virement bancaire',
                  ),
                  const SizedBox(height: AppDimensions.spaceSm),
                  // Option ESPECES
                  _optionMethode(
                    valeur: PaiementInfos.methodeEspeces,
                    icone: Icons.payments_outlined,
                    titre: 'Especes au bureau',
                  ),

                  // Section dynamique selon la methode
                  if (_methode == PaiementInfos.methodeVirement) ...[
                    const SizedBox(height: AppDimensions.spaceLg),
                    _sectionVirement(),
                  ],
                  if (_methode == PaiementInfos.methodeEspeces) ...[
                    const SizedBox(height: AppDimensions.spaceLg),
                    _sectionEspeces(),
                  ],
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
                  Text('Envoyer le paiement', style: AppTextStyles.button),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Une option de methode (radio).
  Widget _optionMethode({
    required String valeur,
    required IconData icone,
    required String titre,
  }) {
    final choisi = _methode == valeur;
    return GestureDetector(
      onTap: () => setState(() => _methode = valeur),
      child: Container(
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
          children: [
            Icon(
              choisi ? Icons.radio_button_checked : Icons.radio_button_off,
              color: choisi ? AppColors.primary : AppColors.textLight,
              size: 22,
            ),
            const SizedBox(width: AppDimensions.spaceSm),
            Icon(icone, size: 20, color: AppColors.textSecondary),
            const SizedBox(width: AppDimensions.spaceSm),
            Text(titre, style: AppTextStyles.body),
          ],
        ),
      ),
    );
  }

  /// Section VIREMENT : infos bancaires + choix du justificatif.
  Widget _sectionVirement() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Carte infos bancaires
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppDimensions.spaceMd),
          decoration: BoxDecoration(
            color: AppColors.primaryBg,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
            border: Border.all(color: AppColors.primary),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.smartphone, color: AppColors.primary),
                  const SizedBox(width: AppDimensions.spaceSm),
                  Text(
                    PaiementInfos.numeroVirement,
                    style: AppTextStyles.h3.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spaceSm),
              Text(
                'Effectuez le virement vers ce numero via l\'une des applications :',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption,
              ),
              const SizedBox(height: AppDimensions.spaceSm),
              Wrap(
                spacing: AppDimensions.spaceXs,
                runSpacing: AppDimensions.spaceXs,
                alignment: WrapAlignment.center,
                children: PaiementInfos.applications
                    .map((app) => _chip(app))
                    .toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spaceMd),

        // Choix du justificatif
        Text(
          'Capture de la transaction *',
          style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: AppDimensions.spaceSm),

        // Bouton choisir image / apercu
        if (_justificatifBytes == null)
          OutlinedButton.icon(
            onPressed: _choisirImage,
            icon: const Icon(Icons.image_outlined),
            label: const Text('Choisir une image'),
            style: OutlinedButton.styleFrom(
              padding:
              const EdgeInsets.symmetric(vertical: AppDimensions.spaceMd),
              side: const BorderSide(color: AppColors.borderMedium),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.all(AppDimensions.spaceSm),
            decoration: BoxDecoration(
              color: AppColors.successBg,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
              border: Border.all(color: AppColors.success),
            ),
            child: Row(
              children: [
                const Icon(Icons.check_circle,
                    color: AppColors.success, size: 20),
                const SizedBox(width: AppDimensions.spaceSm),
                Expanded(
                  child: Text(
                    _justificatifNom ?? 'Image selectionnee',
                    style: AppTextStyles.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                TextButton(
                  onPressed: _choisirImage,
                  child: const Text('Changer'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// Section ESPECES : instructions pour payer au bureau.
  Widget _sectionEspeces() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.store, size: 18, color: AppColors.infoText),
          const SizedBox(width: AppDimensions.spaceSm),
          Expanded(
            child: Text(
              'Veuillez vous presenter au bureau Khidmatak a Nouakchott avec '
                  'le montant en especes. Notre agent validera votre paiement a '
                  'votre arrivee et vous transmettra le contact du travailleur.',
              style: AppTextStyles.caption.copyWith(color: AppColors.infoText),
            ),
          ),
        ],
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

  Widget _chip(String texte) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceSm,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        border: Border.all(color: AppColors.primary),
      ),
      child: Text(
        texte,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.primary,
        ),
      ),
    );
  }
}