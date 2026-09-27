import 'package:flutter/material.dart';

class SuspendReasonDialog extends StatefulWidget {
  final String targetName;

  const SuspendReasonDialog({super.key, required this.targetName});

  @override
  State<SuspendReasonDialog> createState() => _SuspendReasonDialogState();
}

class _SuspendReasonDialogState extends State<SuspendReasonDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Suspend ${widget.targetName}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Please provide a reason for this suspension:'),
          const SizedBox(height: 12),
          TextField(
            controller: _reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'e.g. Violation of terms, spam, etc.',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, null),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final reason = _reasonController.text.trim();
            if (reason.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Reason is required to suspend.')),
              );
              return;
            }
            Navigator.pop(context, reason);
          },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          child: const Text('Suspend', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
