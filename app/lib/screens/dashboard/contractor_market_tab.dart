import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';

class ContractorMarketTab extends StatelessWidget {
  const ContractorMarketTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Available Jobs',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  const Text('Available Now'),
                  Switch(
                    value: authProvider.isAvailable,
                    onChanged: (val) {
                      authProvider.toggleAvailability(val);
                    },
                    activeColor: Theme.of(context).primaryColor,
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: Text(
              'No jobs available right now.',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}
