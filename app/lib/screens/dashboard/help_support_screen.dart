import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How can we help?',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'We are here to assist you with any questions about our platform or services.',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 32),
            _buildSupportOption(
              context,
              Icons.email_outlined,
              'Email Support',
              'Contact us via email for non-urgent inquiries.',
              'support@kaamdown.com',
            ),
            _buildSupportOption(
              context,
              Icons.chat_bubble_outline,
              'Live Chat',
              'Chat with our support agents for immediate help.',
              'Available Mon-Fri, 9am-5pm',
            ),
            _buildSupportOption(
              context,
              Icons.help_outline,
              'Help Center',
              'Browse our documentation and guides.',
              'docs.kaamdown.com',
            ),
            const SizedBox(height: 32),
            const Text(
              'Frequently Asked Questions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildFAQItem(
              'How do I post a job?',
              'Navigate to the Market tab and tap the "+" button to start creating a new job post.',
            ),
            _buildFAQItem(
              'How do I get paid?',
              'Payments are handled directly between the client and contractor. We recommend agreeing on terms before starting work.',
            ),
            _buildFAQItem(
              'How do I change my profile type?',
              'You can switch between Client and Contractor modes from the Profile tab.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportOption(BuildContext context, IconData icon, String title, String description, String actionText) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.green),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(description, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                const SizedBox(height: 4),
                Text(actionText, style: const TextStyle(fontSize: 14, color: Colors.green, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return ExpansionTile(
      title: Text(question, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(answer, style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.5)),
        ),
      ],
      shape: const RoundedRectangleBorder(side: BorderSide.none),
    );
  }
}
