import 'package:flutter/material.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Security'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Privacy & Security',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            _buildSection(
              'Your Data Privacy',
              'We take your privacy seriously. All personal information, including contact details and location data, is encrypted both in transit and at rest. We never sell your personal information to third-party advertisers.',
            ),
            _buildSection(
              'Account Security',
              'We use secure authentication methods to protect your account. We recommend using a strong, unique password and enabling two-factor authentication if available through your linked accounts.',
            ),
            _buildSection(
              'Location Services',
              'Kaam Down uses your location to show you relevant job opportunities and nearby contractors. You can manage these permissions at any time through your device settings.',
            ),
            _buildSection(
              'Communication Safety',
              'When communicating through the app, we monitor for suspicious activity to ensure a safe environment for both clients and contractors. Always keep your communications within the platform.',
            ),
            _buildSection(
              'Data Retention',
              'We retain your data only as long as necessary to provide our services. You can request account deletion at any time, which will remove your personal data from our active systems.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: TextStyle(fontSize: 16, height: 1.5, color: Colors.grey.shade800),
          ),
        ],
      ),
    );
  }
}
