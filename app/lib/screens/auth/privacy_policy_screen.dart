import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Privacy Policy',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              'Last Updated: April 2026',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 32),
            _buildLegalSection(
              '1. Introduction',
              'Kaam Down ("we", "us", or "our") is committed to protecting your privacy. This Privacy Policy explains how your personal information is collected, used, and disclosed by Kaam Down.',
            ),
            _buildLegalSection(
              '2. Information We Collect',
              'We collect information that you provide directly to us when you create an account, post a job, or apply for a job. This includes your name, email address, phone number, location, and any photos or descriptions you upload.',
            ),
            _buildLegalSection(
              '3. Use of Your Information',
              'We use the information we collect to connect clients with contractors, facilitate communication, improve our services, and ensure the safety and security of our platform users.',
            ),
            _buildLegalSection(
              '4. Sharing of Information',
              'We share your information with other users of the platform only as necessary to facilitate the services you request. For example, a client will see a contractor\'s profile when they apply for a job.',
            ),
            _buildLegalSection(
              '5. Data Security',
              'We implement industry-standard security measures to protect your data. However, no method of transmission over the internet or electronic storage is 100% secure.',
            ),
            _buildLegalSection(
              '6. Your Rights',
              'You have the right to access, update, or delete your personal information at any time through your account settings or by contacting our support team.',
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
