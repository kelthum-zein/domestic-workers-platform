import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/app_dimensions.dart';
import '../../core/app_text_styles.dart';
import '../../core/app_strings.dart';
import '../../models/notification_model.dart';
import '../../providers/notification_provider.dart';

/// Page "Mes notifications", identique a notifications.html.
/// - Affiche les notifications (plus recentes en premier).
/// - Met en evidence celles qui etaient non-lues a l'ouverture (badge "Nouveau").
/// - Marque tout comme lu a l'ouverture (comme le site).
/// - Conserve le format multi-lignes des messages.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // A l'ouverture : charger + marquer tout comme lu (comme le site).
      context.read<NotificationProvider>().chargerEtMarquerLu();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<NotificationProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mes notifications')),
      body: RefreshIndicator(
        onRefresh: () => provider.chargerEtMarquerLu(),
        color: AppColors.primary,
        child: _corps(provider),
      ),
    );
  }

  Widget _corps(NotificationProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.spaceXl),
            child: Column(
              children: [
                const Icon(Icons.error_outline,
                    size: 48, color: AppColors.danger),
                const SizedBox(height: AppDimensions.spaceMd),
                Text(provider.errorMessage!,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall),
                const SizedBox(height: AppDimensions.spaceMd),
                ElevatedButton(
                  onPressed: () => provider.chargerEtMarquerLu(),
                  child: const Text(AppStrings.retry),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (provider.notifications.isEmpty) {
      return ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppDimensions.space2xl),
            child: Column(
              children: [
                const Icon(Icons.notifications_off_outlined,
                    size: 48, color: AppColors.textLight),
                const SizedBox(height: AppDimensions.spaceMd),
                Text('Aucune notification', style: AppTextStyles.h4),
                const SizedBox(height: AppDimensions.spaceXs),
                Text(
                  'Vous n\'avez pas encore recu de notification.',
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
      itemCount: provider.notifications.length,
      itemBuilder: (context, index) {
        final notif = provider.notifications[index];
        // Etait-elle non-lue a l'ouverture ? (pour le surlignage)
        final etaitNonLue = provider.idsNonLusAvant.contains(notif.id);
        return _carteNotification(notif, etaitNonLue);
      },
    );
  }

  /// Une carte de notification. Surlignee si elle etait non-lue.
  Widget _carteNotification(NotificationModel notif, bool etaitNonLue) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppDimensions.spaceMd),
      padding: const EdgeInsets.all(AppDimensions.spaceMd),
      decoration: BoxDecoration(
        // Fond legerement colore si non-lue, sinon blanc
        color: etaitNonLue ? AppColors.primaryBg : AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(
          color: etaitNonLue ? AppColors.primary : AppColors.borderLight,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icone cloche
          Container(
            padding: const EdgeInsets.all(AppDimensions.spaceSm),
            decoration: BoxDecoration(
              color: etaitNonLue ? AppColors.primary : AppColors.bgMain,
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            ),
            child: Icon(
              Icons.notifications,
              size: 18,
              color: etaitNonLue ? AppColors.textWhite : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppDimensions.spaceMd),

          // Contenu
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Titre + badge "Nouveau"
                Row(
                  children: [
                    Expanded(
                      child: Text(notif.titre, style: AppTextStyles.h4),
                    ),
                    if (etaitNonLue) ...[
                      const SizedBox(width: AppDimensions.spaceXs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppDimensions.spaceSm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          borderRadius:
                          BorderRadius.circular(AppDimensions.radiusFull),
                        ),
                        child: const Text(
                          'Nouveau',
                          style: TextStyle(
                            color: AppColors.textWhite,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppDimensions.spaceXs),

                // Message (multi-lignes conserve)
                Text(notif.message, style: AppTextStyles.bodySmall),
                const SizedBox(height: AppDimensions.spaceSm),

                // Date
                Row(
                  children: [
                    const Icon(Icons.access_time,
                        size: 12, color: AppColors.textLight),
                    const SizedBox(width: AppDimensions.spaceXs),
                    Text(_formaterDate(notif.dateCreation),
                        style: AppTextStyles.caption),
                  ],
                ),
              ],
            ),
          ),
        ],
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