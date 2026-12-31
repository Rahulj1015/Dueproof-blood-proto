import 'package:flutter/material.dart';

import 'app_state.dart';
import 'l10n/app_labels.dart';
import 'services/notification_service.dart';
import 'services/billing_service.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_shell.dart';

class DueProofApp extends StatefulWidget {
  const DueProofApp({super.key});

  @override
  State<DueProofApp> createState() => _DueProofAppState();
}

class _DueProofAppState extends State<DueProofApp> {
  final state = DueProofState();

  @override
  void initState() {
    super.initState();
    NotificationService.instance.initialize();
    BillingService.instance.initialize(state.setPro);
    state.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final labels = AppLabels(state.language);
        return MaterialApp(
          title: 'DueProof',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFFDFCF8),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFB45309),
              secondary: Color(0xFF16794A),
              surface: Color(0xFFFDFCF8),
              error: Color(0xFFB42318),
              onPrimary: Colors.white,
              onSecondary: Colors.white,
              onSurface: Color(0xFF171717),
              onError: Colors.white,
            ),
            textTheme: const TextTheme(
              bodyLarge: TextStyle(fontSize: 18, color: Color(0xFF171717)),
              bodyMedium: TextStyle(fontSize: 16, color: Color(0xFF171717)),
              titleLarge: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Color(0xFF171717),
              ),
            ),
            dividerColor: const Color(0xFFE7E3D8),
            cardTheme: const CardThemeData(
              color: Colors.white,
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                side: BorderSide(color: Color(0xFFE7E3D8)),
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
          ),
          home: state.isLoading
              ? const Scaffold(body: Center(child: CircularProgressIndicator()))
              : !state.hasChosenLanguage
              ? OnboardingScreen(state: state, labels: labels)
              : MainShell(state: state, labels: labels),
        );
      },
    );
  }
}
