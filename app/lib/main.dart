import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:app/l10n/app_localizations.dart';

import 'package:app/firebase_options.dart';
import 'package:app/core/theme.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/category_provider.dart';
import 'package:app/providers/language_provider.dart';
import 'package:app/screens/splash_screen.dart';
import 'package:app/screens/landing_screen.dart';
import 'package:app/screens/role_selection_screen.dart';
import 'package:app/screens/dashboard_screen.dart';
import 'package:app/screens/registration_details_screen.dart';
import 'package:app/screens/helper_skills_screen.dart';
import 'package:app/screens/admin/admin_console_screen.dart';
import 'package:app/services/tour_service.dart';
import 'package:app/services/version_service.dart';
import 'package:app/services/deep_link_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await TourService.init();
  await VersionService.init();
  runApp(const KaamDownApp());
}

class KaamDownApp extends StatelessWidget {
  const KaamDownApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CategoryProvider()..fetchCategories()),
        ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return MaterialApp(
            navigatorKey: DeepLinkService.instance.navigatorKey,
            title: 'Kaam Down',
            theme: AppTheme.theme,
            debugShowCheckedModeBanner: false,
            locale: languageProvider.currentLocale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', ''),
              Locale('hi', ''),
              Locale('bn', ''),
              Locale('ur', ''),
            ],
            home: const AuthWrapper(),
          );
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    DeepLinkService.instance.init();
    // Splash screen now handles its own timing
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (_showSplash) {
      return SplashScreen(
        onFinish: () {
          if (mounted) {
            setState(() {
              _showSplash = false;
            });
          }
        },
      );
    }

    if (authProvider.isAuthenticated) {
      if (authProvider.isAdmin) {
        return const AdminConsoleScreen();
      }
      if (authProvider.activeMode == null) {
        return const RoleSelectionScreen();
      }
      if (!authProvider.profileCompleted) {
        return const RegistrationDetailsScreen();
      }
      if (authProvider.activeMode == 'contractor' &&
          !authProvider.helperProfileCompleted) {
        return const HelperSkillsScreen();
      }
      return const DashboardScreen();
    }

    return const LandingScreen();
  }
}
