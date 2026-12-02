import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../home/home_screen.dart';
import '../apropos/apropos_screen.dart';
import '../reservations/mes_reservations_screen.dart';
import '../notifications/notifications_screen.dart';
import '../profil/profil_screen.dart';

/// Structure principale apres le splash.
/// Le contenu de la barre depend de l'etat de connexion :
/// - Visiteur (non connecte) : Accueil + A propos (comme le site).
/// - Connecte (CLIENT) : Accueil + A propos + Reservations + Notifications + Profil.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Si l'utilisateur est connecte, on charge le compteur de notifications.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.isAuthenticated) {
        context.read<NotificationProvider>().rafraichirCompteur();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final estConnecte = auth.isAuthenticated;
    final unreadCount = context.watch<NotificationProvider>().unreadCount;

    // On construit les pages et les onglets selon l'etat de connexion.
    final List<Widget> pages = [
      const HomeScreen(),
      const AproposScreen(),
      if (estConnecte) ...[
        const MesReservationsScreen(),
        const NotificationsScreen(),
        const ProfilScreen(),
      ],
    ];

    final List<BottomNavigationBarItem> items = [
      const BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        activeIcon: Icon(Icons.home),
        label: 'Accueil',
      ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.info_outline),
        activeIcon: Icon(Icons.info),
        label: 'A propos',
      ),
      if (estConnecte) ...[
        const BottomNavigationBarItem(
          icon: Icon(Icons.event_note_outlined),
          activeIcon: Icon(Icons.event_note),
          label: 'Reservations',
        ),
        BottomNavigationBarItem(
          icon: _iconeAvecBadge(Icons.notifications_outlined, unreadCount),
          activeIcon: _iconeAvecBadge(Icons.notifications, unreadCount),
          label: 'Notifications',
        ),
        const BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          activeIcon: Icon(Icons.person),
          label: 'Profil',
        ),
      ],
    ];

    // Securite : si l'index courant depasse le nombre de pages
    // (ex : apres deconnexion), on revient a l'accueil.
    if (_currentIndex >= pages.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.bgCard,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textLight,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: items,
      ),
    );
  }

  /// Une icone avec un petit badge rouge affichant le nombre de non-lues.
  Widget _iconeAvecBadge(IconData icone, int count) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icone),
        if (count > 0)
          Positioned(
            right: -6,
            top: -4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: AppColors.danger,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                count > 9 ? '9+' : '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textWhite,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  height: 1,
                ),
              ),
            ),
          ),
      ],
    );
  }
}