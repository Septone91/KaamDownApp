import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy Policy'),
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
            const SizedBox(height: 24),
            Text(
              'Last Updated: October 2023\n\nYour privacy is important to us. This privacy policy explains how we collect, use, and share your personal information.\n\n1. Information We Collect\nWe collect information you provide directly to us, such as your name, email address, phone number, and location.\n\n2. How We Use Your Information\nWe use the information we collect to provide, maintain, and improve our services, and to communicate with you.\n\n3. Information Sharing\nWe do not sell your personal information. We may share information with other users (like connecting clients with contractors) to facilitate the service.\n\n4. Data Security\nWe take reasonable measures to help protect information about you from loss, theft, misuse, and unauthorized access.',
              style: TextStyle(fontSize: 16, height: 1.5, color: Colors.grey.shade800),
            ),
          ],
        ),
      ),
    );
  }
}
