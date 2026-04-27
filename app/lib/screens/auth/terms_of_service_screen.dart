import 'package:flutter/material.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Terms of Service'),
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
            const SizedBox(height: 24),
            Text(
              'Last Updated: October 2023\n\nWelcome to Kaam Down. By using our application, you agree to be bound by the following terms and conditions. Please read them carefully.\n\n1. Acceptance of Terms\nBy accessing and using our services, you accept and agree to be bound by the terms and provision of this agreement.\n\n2. User Responsibilities\nUsers are responsible for maintaining the confidentiality of their account information and for all activities that occur under their account.\n\n3. Service Description\nKaam Down is a platform connecting clients with independent contractors for various services.\n\n4. Limitation of Liability\nKaam Down is not liable for any damages that may occur from the use of our services or the interactions between clients and contractors.',
              style: TextStyle(fontSize: 16, height: 1.5, color: Colors.grey.shade800),
            ),
          ],
        ),
      ),
    );
  }
}
