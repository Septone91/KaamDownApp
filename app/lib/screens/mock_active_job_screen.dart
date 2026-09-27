import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:app/services/tour_keys.dart';
import 'package:app/l10n/app_localizations.dart';

class MockActiveJobScreen extends StatefulWidget {
  final bool isForHost;
  final bool isOpenState;
  const MockActiveJobScreen({super.key, this.isForHost = false, this.isOpenState = false});

  @override
  State<MockActiveJobScreen> createState() => _MockActiveJobScreenState();
}

class _MockActiveJobScreenState extends State<MockActiveJobScreen> {
  @override
  Widget build(BuildContext context) {
    return ShowCaseWidget(
      onComplete: (index, key) {
        if (mounted) {
          if (key == TourKeys.hostJobActions) {
            Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MockActiveJobScreen(isForHost: true, isOpenState: false)));
          } else {
            Navigator.pop(context);
          }
        }
      },
      builder: (context) {
        return _MockActiveJobScreenContent(isForHost: widget.isForHost, isOpenState: widget.isOpenState);
      },
    );
  }
}

class _MockActiveJobScreenContent extends StatefulWidget {
  final bool isForHost;
  final bool isOpenState;
  const _MockActiveJobScreenContent({required this.isForHost, required this.isOpenState});

  @override
  State<_MockActiveJobScreenContent> createState() => _MockActiveJobScreenContentState();
}

class _MockActiveJobScreenContentState extends State<_MockActiveJobScreenContent> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.isOpenState) {
        ShowCaseWidget.of(context).startShowCase([TourKeys.hostJobActions]);
      } else if (widget.isForHost) {
        ShowCaseWidget.of(context).startShowCase([TourKeys.hostJobComplete]);
      } else {
        ShowCaseWidget.of(context).startShowCase([TourKeys.helperJobComplete]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Job Details'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          if (widget.isOpenState)
            Showcase(
              key: TourKeys.hostJobActions,
              title: 'Manage Your Job',
              description: 'You can Share, Edit, or Delete your job post at any time.',
              child: Row(
                children: [
                  IconButton(icon: const Icon(Icons.qr_code, color: Colors.blueAccent), onPressed: () {}),
                  IconButton(icon: const Icon(Icons.edit, color: Colors.blueAccent), onPressed: () {}),
                  IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () {}),
                ],
              ),
            ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                       BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: const Text(
                              'Lawn Mowing',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2C3E50),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Text(
                            "\$40",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF27AE60),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Posted Today',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                          Text(
                            'Fixed Price',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(),
                      ),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.access_time, color: Colors.green.shade700, size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('TIMING', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                                const SizedBox(height: 2),
                                const Text(
                                  'Flexible',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.location_on_outlined, color: Colors.green.shade700, size: 20),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('LOCATION', style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                                const SizedBox(height: 2),
                                const Text(
                                  'New York, NY 10001',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(
                            label: Text(
                              'Yard Work',
                              style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.w600),
                            ),
                            backgroundColor: Colors.green.shade50,
                            side: BorderSide.none,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.green.shade50,
                      child: Icon(Icons.person, color: Colors.green.shade700),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isForHost ? 'Helper: John Smith' : 'Host: Jane Doe',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF2C3E50)),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.grey, size: 14),
                              const SizedBox(width: 4),
                              const Text(
                                '5.0 (12 reviews)',
                                style: TextStyle(color: Colors.grey, fontSize: 13),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('LANGUAGE', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                        const Text(
                          'English, Spanish',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2C3E50)),
                        ),
                      ],
                    ),
                  ],
                ),
                const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider()),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Description',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF2C3E50)
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Please mow the front and back lawns. Equipment provided.',
                        style: TextStyle(fontSize: 16, height: 1.5, color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                ),
              ]),
            ),
          ),
          if (!widget.isOpenState)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Showcase(
                  key: widget.isForHost ? TourKeys.hostJobComplete : TourKeys.helperJobComplete,
                  title: widget.isForHost ? AppLocalizations.of(context)!.hostTour10Title : AppLocalizations.of(context)!.helperTour10Title,
                  description: AppLocalizations.of(context)!.helperTour10Body,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Job Complete', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
