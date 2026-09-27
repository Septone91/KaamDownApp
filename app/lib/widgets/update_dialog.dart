import 'package:flutter/material.dart';
import 'package:app/services/version_service.dart';

class UpdateDialog extends StatelessWidget {
  final bool isMandatory;

  const UpdateDialog({super.key, required this.isMandatory});

  @override
  Widget build(BuildContext context) {
    final config = VersionService.remoteConfig;
    final notes = config?.releaseNotes ?? 'A new version is available.';

    return WillPopScope(
      onWillPop: () async => !isMandatory,
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: _buildDialogContent(context, notes),
      ),
    );
  }

  Widget _buildDialogContent(BuildContext context, String notes) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 10.0, offset: Offset(0.0, 10.0)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            isMandatory ? Icons.system_update_alt : Icons.update,
            size: 60,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(height: 16),
          Text(
            isMandatory ? 'Update Required' : 'Update Available',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Text(
            notes,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () {
              VersionService.launchStore();
            },
            child: const Text('Update Now', style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
          if (!isMandatory) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () async {
                await VersionService.markSoftUpdateDismissed();
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: const Text('Later', style: TextStyle(fontSize: 16, color: Colors.grey)),
            ),
          ]
        ],
      ),
    );
  }
}
