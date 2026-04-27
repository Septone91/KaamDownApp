import 'package:flutter/material.dart';

class PrivacySecurityScreen extends StatelessWidget {
  const PrivacySecurityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Security'),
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
            Text(
              'Your privacy and security are our top priorities. We use industry-standard encryption to protect your personal information and ensure that your data is safe with us. We do not sell your data to third parties.',
              style: TextStyle(fontSize: 16, height: 1.5, color: Colors.grey.shade800),
            ),
            const SizedBox(height: 24),
            const Text(
              'Data Collection',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'We collect only the information necessary to provide you with the best possible service, including your name, contact information, and location for matching you with nearby jobs or contractors.',
              style: TextStyle(fontSize: 16, height: 1.5, color: Colors.grey.shade800),
            ),
          ],
        ),
      ),
    );
  }
}
