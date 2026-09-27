import 'package:flutter/material.dart';

class SuspendReasonDialog extends StatefulWidget {
  final String targetName;

  const SuspendReasonDialog({super.key, required this.targetName});

  @override
  State<SuspendReasonDialog> createState() => _SuspendReasonDialogState();
}

class _SuspendReasonDialogState extends State<SuspendReasonDialog> {
  final _reasonController = TextEditingController();
  final _remediationController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    _remediationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Suspend ${widget.targetName}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Please provide a description of the suspension:'),
            const SizedBox(height: 8),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'e.g. Violation of terms, spam, etc.',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Remediation Steps (How can they fix this?):'),
            const SizedBox(height: 8),
            TextField(
              controller: _remediationController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'e.g. Please update your profile picture and contact support.',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final reason = _reasonController.text.trim();
            final remediation = _remediationController.text.trim();
            if (reason.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Description is required.')),
              );
              return;
            }
            if (remediation.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Remediation steps are required.')),
              );
              return;
            }
            Navigator.pop(context, {
              'reason': reason,
              'remediation': remediation,
            });
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Suspend', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
