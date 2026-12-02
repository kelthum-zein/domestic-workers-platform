import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/app_theme.dart';
import 'core/app_strings.dart';
import 'providers/auth_provider.dart';
import 'providers/travailleur_provider.dart';
import 'providers/details_provider.dart';
import 'providers/reservation_provider.dart';
import 'providers/paiement_provider.dart';
import 'providers/evaluation_provider.dart';
import 'providers/notification_provider.dart';
import 'screens/splash/splash_screen.dart';

void main() {
  runApp(const KhidmatakApp());
}

class KhidmatakApp extends StatelessWidget {
  const KhidmatakApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TravailleurProvider()),
        ChangeNotifierProvider(create: (_) => DetailsProvider()),
        ChangeNotifierProvider(create: (_) => ReservationProvider()),
        ChangeNotifierProvider(create: (_) => PaiementProvider()),
        ChangeNotifierProvider(create: (_) => EvaluationProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: MaterialApp(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}