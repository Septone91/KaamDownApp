import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/screens/auth_screen.dart';
import 'package:app/screens/legal_agreements_screen.dart';
import 'package:app/l10n/app_localizations.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCF9F6),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              Text(
                AppLocalizations.of(context)?.letsGetStarted ?? 'Let\'s get you started!',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                AppLocalizations.of(context)?.selectRoleToContinue ?? 'Select your role to continue.',
                style: const TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: _RoleCard(
                      title: AppLocalizations.of(context)?.host ?? 'Host',
                      subtitle: AppLocalizations.of(context)?.findHelpForTasks ?? 'Find help for tasks',
                      imagePath: 'assets/images/host_female.png',
                      onTap: () async {
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        if (authProvider.isAuthenticated) {
                          final agreed = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (agreementContext) => LegalAgreementsScreen(
                                currentStep: 2,
                                totalSteps: 3,
                                onAccepted: () {
                                  Navigator.pop(agreementContext, true);
                                },
                              ),
                            ),
                          );
                          if (agreed == true) {
                            authProvider.createFirestoreProfileIfMissing('client');
                          }
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AuthScreen(role: 'client', isLogin: false),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _RoleCard(
                      title: AppLocalizations.of(context)?.helper ?? 'Helper',
                      subtitle: AppLocalizations.of(context)?.offerYourServices ?? 'Offer your services',
                      imagePath: 'assets/images/helper_male.png',
                      onTap: () async {
                        final authProvider = Provider.of<AuthProvider>(context, listen: false);
                        if (authProvider.isAuthenticated) {
                          final agreed = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (agreementContext) => LegalAgreementsScreen(
                                currentStep: 2,
                                totalSteps: 6,
                                onAccepted: () {
                                  Navigator.pop(agreementContext, true);
                                },
                              ),
                            ),
                          );
                          if (agreed == true) {
                            authProvider.createFirestoreProfileIfMissing('contractor');
                          }
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AuthScreen(role: 'contractor', isLogin: false),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () async {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  } else {
                    await Provider.of<AuthProvider>(context, listen: false).signOut();
                    if (context.mounted) {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    }
                  }
                },
                icon: const Icon(Icons.arrow_back),
                label: Text(AppLocalizations.of(context)?.back ?? 'Back'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 250,
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade500,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
