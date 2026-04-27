import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Service'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Terms of Service',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'Last Updated: April 2026',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 32),
            _buildLegalSection(
              '1. Acceptance of Terms',
              'By accessing and using the Kaam Down application, you agree to comply with and be bound by these Terms of Service. If you do not agree to these terms, please do not use the application.',
            ),
            _buildLegalSection(
              '2. User Accounts',
              'You must be at least 18 years old to create an account. You are responsible for maintaining the security of your account and for all activities that occur under your account.',
            ),
            _buildLegalSection(
              '3. Platform Services',
              'Kaam Down is a marketplace that connects clients with independent contractors. We do not employ contractors and are not responsible for the quality, safety, or legality of the services provided.',
            ),
            _buildLegalSection(
              '4. Payments and Fees',
              'Payments are negotiated directly between clients and contractors. We may introduce platform fees in the future, which will be communicated clearly to users.',
            ),
            _buildLegalSection(
              '5. Prohibited Conduct',
              'Users are prohibited from using the platform for any illegal activities, harassment, or providing false information. We reserve the right to terminate accounts that violate these rules.',
            ),
            _buildLegalSection(
              '6. Limitation of Liability',
              'To the maximum extent permitted by law, Kaam Down shall not be liable for any indirect, incidental, or consequential damages resulting from your use of the platform.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegalSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(fontSize: 15, height: 1.6, color: Colors.grey.shade800),
          ),
        ],
      ),
    );
  }
}
