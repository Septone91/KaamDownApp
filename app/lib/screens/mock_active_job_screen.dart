import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:app/services/tour_keys.dart';
import 'package:app/l10n/app_localizations.dart';

class MockActiveJobScreen extends StatefulWidget {
  final bool isForHost;
  const MockActiveJobScreen({super.key, this.isForHost = false});

  @override
  State<MockActiveJobScreen> createState() => _MockActiveJobScreenState();
}

class _MockActiveJobScreenState extends State<MockActiveJobScreen> {
  // Removed duplicate initState since child widget handles showcase.

  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      onComplete: (index, key) {
        if (mounted) {
          Navigator.pop(context);
        }
      },
      builder: (context) {
        // We have to put the startShowCase inside a child that has the ShowCaseWidget context.
        return _MockActiveJobScreenContent(isForHost: widget.isForHost);
      },
    );
  }
}

class _MockActiveJobScreenContent extends StatefulWidget {
  final bool isForHost;
  const _MockActiveJobScreenContent({required this.isForHost});

  @override
  State<_MockActiveJobScreenContent> createState() => _MockActiveJobScreenContentState();
}

class _MockActiveJobScreenContentState extends State<_MockActiveJobScreenContent> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ShowCaseWidget.of(context).startShowCase([widget.isForHost ? TourKeys.hostJobComplete : TourKeys.helperJobComplete]);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Active Job'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Lawn Mowing', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(widget.isForHost ? 'Helper: John Smith' : 'Host: Jane Doe'),
                    const SizedBox(height: 16),
                    const Text('Please mow the front and back lawns. Equipment provided.'),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Showcase(
              key: widget.isForHost ? TourKeys.hostJobComplete : TourKeys.helperJobComplete,
              title: widget.isForHost ? AppLocalizations.of(context)!.hostTour10Title : AppLocalizations.of(context)!.helperTour10Title,
              description: widget.isForHost ? AppLocalizations.of(context)!.hostTour10Body : AppLocalizations.of(context)!.helperTour10Body,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: Colors.green,
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Mark as Complete', style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
