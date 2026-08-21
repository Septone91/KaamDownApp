import 'package:flutter/material.dart';
import 'package:app/screens/auth/terms_of_service_screen.dart';
import 'package:app/screens/auth/privacy_policy_screen.dart';
import 'package:app/widgets/onboarding_progress_bar.dart';

class LegalAgreementsScreen extends StatefulWidget {
  final VoidCallback onAccepted;
  final int currentStep;
  final int totalSteps;

  const LegalAgreementsScreen({
    super.key,
    required this.onAccepted,
    required this.currentStep,
    required this.totalSteps,
  });

  @override
  State<LegalAgreementsScreen> createState() => _LegalAgreementsScreenState();
}

class _LegalAgreementsScreenState extends State<LegalAgreementsScreen> {
  bool _agreedToTerms = false;
  bool _agreedToPrivacy = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Legal & Agreements')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              OnboardingProgressBar(
                currentStep: widget.currentStep,
                totalSteps: widget.totalSteps,
              ),
              const SizedBox(height: 24),
              const Icon(Icons.gavel, size: 64, color: Colors.grey),
              const SizedBox(height: 24),
              const Text(
                'Please review and accept our terms before continuing.',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              _buildAgreementTile(
                title: 'Terms of Service',
                subtitle:
                    'I agree to the Kaam Down Terms of Service, which govern the use of the platform and the responsibilities of Hosts and Helpers.',
                value: _agreedToTerms,
                onChanged: (val) =>
                    setState(() => _agreedToTerms = val ?? false),
                onLinkTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const TermsOfServiceScreen()));
                },
              ),
              const SizedBox(height: 16),
              _buildAgreementTile(
                title: 'Privacy Policy',
                subtitle:
                    'I have read and understand the Privacy Policy, including how city/zip data is used but no specific addresses are shown.',
                value: _agreedToPrivacy,
                onChanged: (val) =>
                    setState(() => _agreedToPrivacy = val ?? false),
                onLinkTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()));
                },
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: (_agreedToTerms && _agreedToPrivacy)
                    ? widget.onAccepted
                    : null,
                child: const Text('Accept & Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAgreementTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool?> onChanged,
    required VoidCallback onLinkTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: CheckboxListTile(
        value: value,
        onChanged: onChanged,
        title: Row(
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onLinkTap,
              child: const Icon(
                Icons.open_in_new,
                size: 16,
                color: Colors.blue,
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(subtitle, style: const TextStyle(height: 1.3)),
        ),
        activeColor: Theme.of(context).primaryColor,
        controlAffinity: ListTileControlAffinity.leading,
        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
    );
  }
}
