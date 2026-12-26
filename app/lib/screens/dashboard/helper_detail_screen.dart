import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/widgets/report_dialog.dart';
import 'package:app/screens/jobs/create_job_post_screen.dart';
import 'package:app/screens/dashboard/user_reviews_screen.dart';
import 'package:app/widgets/guest_blur_overlay.dart';
import 'package:app/screens/landing_screen.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HelperDetailScreen extends StatefulWidget {
  final String helperId;
  final Map<String, dynamic> helperData;
  final String? jobId;
  final List<DocumentSnapshot>? applications;
  final int? currentAppIndex;

  const HelperDetailScreen({
    super.key,
    required this.helperId,
    required this.helperData,
    this.jobId,
    this.applications,
    this.currentAppIndex,
  });

  @override
  State<HelperDetailScreen> createState() => _HelperDetailScreenState();
}

class _HelperDetailScreenState extends State<HelperDetailScreen> {
  late String _helperId;
  late Map<String, dynamic> _helperData;
  late int _currentIndex;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _helperId = widget.helperId;
    _helperData = widget.helperData;
    _currentIndex = widget.currentAppIndex ?? 0;
  }

  Future<void> _loadApplicant(int index) async {
    if (widget.applications == null) return;
    setState(() => _isLoading = true);
    final app = widget.applications![index];
    final uid = app.id;
    final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)');
    final userDoc = await db.collection('users').doc(uid).get();
    if (userDoc.exists && mounted) {
      setState(() {
        _currentIndex = index;
        _helperId = uid;
        _helperData = userDoc.data() as Map<String, dynamic>;
        _isLoading = false;
      });
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _nextApplicant() {
    if (widget.applications != null && _currentIndex < widget.applications!.length - 1) {
      _loadApplicant(_currentIndex + 1);
    }
  }

  void _prevApplicant() {
    if (widget.applications != null && _currentIndex > 0) {
      _loadApplicant(_currentIndex - 1);
    }
  }

  Widget _buildMiniTag(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey.shade700,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = !Provider.of<AuthProvider>(context, listen: false).isAuthenticated;

    final name = _helperData['name'] ?? 'Unknown Helper';
    final city = _helperData['city'] ?? '';
    final state = _helperData['state'] ?? '';
    final location = '$city, $state'.trim();
    final bio = _helperData['bio'] ?? 'No bio provided.';
    final rate = _helperData['hourlyRate'] != null ? '\$${_helperData['hourlyRate']}/hr' : 'Rate not set';
    final skills = List<String>.from(_helperData['skills'] ?? []);
    final List<String> portfolioUrls = _helperData['portfolioUrls'] != null ? List<String>.from(_helperData['portfolioUrls']) : [];
    
    final averageRating = (_helperData['averageRating'] as num?)?.toDouble() ?? (_helperData['contractorRating'] as num?)?.toDouble() ?? 0.0;
    final reviewCount = (_helperData['reviewCount'] as num?)?.toInt() ?? (_helperData['contractorReviewCount'] as num?)?.toInt() ?? 0;

    final String currentUserId = Provider.of<AuthProvider>(context, listen: false).user?.uid ?? '';
    
    List<Widget> appBarActions = [];
    if (widget.applications != null && widget.applications!.length > 1) {
      appBarActions.addAll([
        IconButton(
          icon: const Icon(Icons.arrow_upward),
          onPressed: _currentIndex > 0 ? _prevApplicant : null,
        ),
        IconButton(
          icon: const Icon(Icons.arrow_downward),
          onPressed: _currentIndex < widget.applications!.length - 1 ? _nextApplicant : null,
        ),
      ]);
    }

    if (currentUserId.isNotEmpty && currentUserId != _helperId) {
      appBarActions.add(
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'report') {
              showDialog(
                context: context,
                builder: (ctx) => ReportDialog(
                  targetType: 'user',
                  targetId: _helperId,
                  targetName: name,
                ),
              );
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'report',
              child: Row(
                children: [
                  Icon(Icons.flag, color: Colors.red, size: 20),
                  SizedBox(width: 8),
                  Text('Report Helper', style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('Helper Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFFFAFAFA),
        foregroundColor: Colors.black87,
        actions: appBarActions.isNotEmpty ? appBarActions : null,
      ),
      bottomNavigationBar: Provider.of<AuthProvider>(context).user?.uid != _helperId
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: isGuest 
                  ? ElevatedButton(
                      onPressed: () {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const LandingScreen()),
                          (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF889B77),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(56),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text('Sign Up to Hire', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    )
                  : (widget.jobId != null) 
                    ? Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                // Reject logic
                                final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)');
                                await db.collection('jobs').doc(widget.jobId).collection('applications').doc(_helperId).delete();
                                if (context.mounted) Navigator.pop(context);
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Reject', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)');
                                await db.collection('jobs').doc(widget.jobId).update({
                                  'status': 'active',
                                  'assignedContractorId': _helperId,
                                });
                                await db.collection('users').doc(_helperId).collection('notifications').add({
                                  'title': 'Application Accepted!',
                                  'message': 'You have been accepted for a job.',
                                  'type': 'job_accepted',
                                  'jobId': widget.jobId,
                                  'read': false,
                                  'createdAt': FieldValue.serverTimestamp(),
                                });
                                if (context.mounted) {
                                  Navigator.pop(context);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Accept', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      )
                    : ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CreateJobPostScreen(
                                privateContractorId: _helperId,
                                privateContractorName: name,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF889B77),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(56),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Text('Hire Helper', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
              ),
            )
          : null,
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator()) 
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: const Color(0xFFF0F4EC),
                    child: Icon(Icons.person, size: 40, color: const Color(0xFF98A3B6)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                        ),
                        const SizedBox(height: 6),
                        GuestBlurOverlay(
                          isGuest: isGuest,
                          child: Row(
                            children: [
                              Icon(Icons.location_on_outlined, size: 16, color: Colors.grey.shade600),
                              const SizedBox(width: 4),
                              Text(
                                location,
                                style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => UserReviewsScreen(
                                      userId: _helperId,
                                      userName: name,
                                      isForHost: false,
                                    ),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  const Icon(Icons.star_outline, size: 16, color: Colors.amber),
                                  const SizedBox(width: 4),
                                  Text(
                                    reviewCount > 0 
                                        ? '${averageRating.toStringAsFixed(1)} ($reviewCount)' 
                                        : 'New',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2C3E50),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(Icons.attach_money, size: 16, color: const Color(0xFF6F8B60)),
                            const SizedBox(width: 2),
                            Text(
                              rate,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bio Section
            GuestBlurOverlay(
              isGuest: isGuest,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F6F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Bio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF2C3E50))),
                    const SizedBox(height: 12),
                    Text(
                      bio,
                      style: TextStyle(fontSize: 15, height: 1.5, color: Colors.grey.shade700),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Skills Section
            const Text('Skills', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF2C3E50))),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: skills.map((s) => _buildMiniTag(context, s)).toList(),
            ),
            
            // Portfolio Section
            if (portfolioUrls.isNotEmpty) ...[
              const SizedBox(height: 32),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Portfolio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF2C3E50))),
                  const Spacer(),
                  Text('${portfolioUrls.length}/6', style: const TextStyle(color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: portfolioUrls.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: FileImage(File(portfolioUrls[index])),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
