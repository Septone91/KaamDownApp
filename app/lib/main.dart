import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:app/firebase_options.dart';
import 'package:app/core/theme.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/providers/category_provider.dart';
import 'package:app/screens/splash_screen.dart';
import 'package:app/screens/landing_screen.dart';
import 'package:app/screens/role_selection_screen.dart';
import 'package:app/screens/dashboard_screen.dart';
import 'package:app/screens/registration_details_screen.dart';
import 'package:app/screens/helper_skills_screen.dart';
import 'package:app/screens/admin/admin_console_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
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
      ],
      child: MaterialApp(
        title: 'Kaam Down',
        theme: AppTheme.theme,
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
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
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() {
          _showSplash = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    if (authProvider.isAuthenticated) {
      if (authProvider.isAdmin) {
        return const AdminConsoleScreen();
      }
      if (authProvider.userRole == null) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (!authProvider.profileCompleted) {
        return const RegistrationDetailsScreen();
      }
      if (authProvider.userRole == 'contractor' &&
          !authProvider.helperProfileCompleted) {
        return const HelperSkillsScreen();
      }
      return const DashboardScreen();
    }

    if (_showSplash) {
      return const SplashScreen();
    }

    return const LandingScreen();
  }
}
