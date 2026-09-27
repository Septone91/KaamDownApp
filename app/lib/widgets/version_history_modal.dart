import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:app/services/version_service.dart';

class VersionHistoryModal extends StatefulWidget {
  const VersionHistoryModal({super.key});

  @override
  State<VersionHistoryModal> createState() => _VersionHistoryModalState();
}

class _VersionHistoryModalState extends State<VersionHistoryModal> {
  String _changelog = 'Loading...';

  @override
  void initState() {
    super.initState();
    _loadChangelog();
  }

  Future<void> _loadChangelog() async {
    try {
      final text = await rootBundle.loadString('../VERSION_HISTORY.md');
      setState(() {
        _changelog = text;
      });
    } catch (e) {
      setState(() {
        _changelog = 'Version history could not be loaded.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentVer = VersionService.currentVersion;
    final currentBuild = VersionService.currentBuild;

    return Container(
      padding: const EdgeInsets.all(20),
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'App Version',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
          Text(
            'v$currentVer (Build $currentBuild)',
            style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
          ),
          const SizedBox(height: 20),
          const Text(
            "What's New",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          Expanded(
            child: SingleChildScrollView(
              child: Text(
                _changelog,
                style: const TextStyle(fontSize: 14, height: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
