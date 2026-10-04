import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/screens/jobs/create_job_post_screen.dart';
import 'package:app/screens/dashboard/helper_detail_screen.dart';
import 'package:app/screens/jobs/job_review_screen.dart';
import 'package:app/screens/dashboard/user_reviews_screen.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import 'package:app/screens/dashboard_screen.dart';
import 'package:app/utils/share_utils.dart';
import 'package:app/widgets/share_qr_dialog.dart';
import 'package:app/widgets/report_dialog.dart';
import 'package:app/widgets/guest_blur_overlay.dart';
import 'package:app/screens/landing_screen.dart';
import 'package:app/widgets/qr_code_widget.dart';

class JobDetailScreen extends StatelessWidget {
  final String jobId;

  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: '(default)',
    );
    final authProvider = Provider.of<AuthProvider>(context);
    final String uid = authProvider.user?.uid ?? '';
    final bool isGuest = !authProvider.isAuthenticated;

    return StreamBuilder<DocumentSnapshot>(
      stream: db.collection('jobs').doc(jobId).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return Scaffold(body: Center(child: Text('Error: ${snapshot.error}')));
        }
        if (!snapshot.hasData || !snapshot.data!.exists) {
          return const Scaffold(body: Center(child: Text('Job not found or deleted.')));
        }

        final data = snapshot.data!.data() as Map<String, dynamic>;
        final List<String> photoUrls = data['photoUrls'] != null ? List<String>.from(data['photoUrls']).where((url) => url.trim().isNotEmpty).toList() : [];
        final List<String> subcategories = data['subcategories'] != null ? List<String>.from(data['subcategories']) : [];

        bool showActions = uid == data['clientId'] &&
            data['status'] != 'completed' &&
            data['status'] != 'archived' &&
            data['clientReviewStatus'] != 'completed' &&
            data['contractorReviewStatus'] != 'completed';

        List<Widget> appBarActions = [];
        
        if (authProvider.isAdmin) {
          if (data['status'] == 'paused') {
            appBarActions.add(
              IconButton(
                tooltip: 'Admin Unsuspend Job',
                icon: const Icon(Icons.play_circle_outline, color: Colors.green),
                onPressed: () async {
                  await db.collection('jobs').doc(jobId).update({'status': 'open'});
                },
              ),
            );
          } else {
            appBarActions.add(
              IconButton(
                tooltip: 'Admin Suspend Job',
                icon: const Icon(Icons.pause_circle_outline, color: Colors.orange),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: const Text('Admin Suspend Job'),
                      content: const Text('Are you sure you want to suspend this job? It will be put in a paused state and removed from the open market.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text('Suspend', style: TextStyle(color: Colors.orange)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await db.collection('jobs').doc(jobId).update({'status': 'paused'});
                  }
                },
              ),
            );
          }

          appBarActions.add(
            IconButton(
              tooltip: 'Admin Delete Job',
              icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Admin Delete Job'),
                    content: const Text('Are you sure you want to completely delete this job?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await db.collection('jobs').doc(jobId).delete();
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                }
              },
            ),
          );
        }

        if (uid != '' && uid != data['clientId']) {
          appBarActions.add(
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'report') {
                  showDialog(
                    context: context,
                    builder: (ctx) => ReportDialog(
                      targetType: 'job',
                      targetId: jobId,
                      targetName: data['title'] ?? 'Job Posting',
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
                      Text('Report Job', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }
        
        if (data['status'] == 'open' && data['isPrivate'] != true) {
          appBarActions.add(
            IconButton(
              icon: const Icon(Icons.qr_code, color: Colors.blueAccent),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (ctx) => ShareQrDialog(
                    title: 'Share Job Post',
                    description: 'Let others scan this code to view the job details and apply.',
                    url: ShareUtils.generateJobUrl(jobId),
                  ),
                );
              },
            ),
          );
        }

        if (showActions) {
          appBarActions.addAll([
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.blueAccent),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateJobPostScreen(
                      existingJobId: jobId,
                      existingJobData: data,
                    ),
                  ),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.redAccent),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Job'),
                    content: const Text('Are you sure you want to delete this job? This action cannot be undone.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, false),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(ctx, true),
                        child: const Text('Delete', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await db.collection('jobs').doc(jobId).delete();
                  if (context.mounted) {
                    Navigator.pop(context);
                  }
                }
              },
            ),
          ]);
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            title: const Text('Job Details'),
            elevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black87,
            actions: appBarActions.isNotEmpty ? appBarActions : null,
          ),
          bottomNavigationBar: (data['status'] == 'active' &&
                  (uid == data['clientId'] || uid == data['assignedContractorId']))
              ? SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
                    child: _buildReviewAction(context, data, uid, jobId),
                  ),
                )
              : null,
          body: CustomScrollView(
            slivers: [
              if (data['status'] == 'completed')
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.only(left: 16, right: 16, top: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_outline, color: Colors.blue.shade700),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'This job has been completed.',
                            style: TextStyle(
                              color: Colors.blue.shade900,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (data['status'] != 'open' && data['status'] != 'completed' && uid != data['clientId'] && uid != data['assignedContractorId'] && uid != data['invitedContractorId'])
                SliverToBoxAdapter(
                  child: Container(
                    margin: const EdgeInsets.only(left: 16, right: 16, top: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.amber.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.amber.shade800),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'This job is no longer available in the open market.',
                            style: TextStyle(
                              color: Colors.amber.shade900,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (photoUrls.isNotEmpty)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 250,
                    child: PageView.builder(
                      itemCount: photoUrls.length,
                      itemBuilder: (context, index) {
                        final url = photoUrls[index];
                        final isNetwork = url.startsWith('http');
                        return Container(
                          color: Colors.grey.shade200,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              isNetwork
                                  ? Image.network(
                                      url,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image_not_supported, color: Colors.grey, size: 50)),
                                    )
                                  : Image.file(
                                      File(url),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image_not_supported, color: Colors.grey, size: 50)),
                                    ),
                              if (authProvider.isAdmin)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      icon: const Icon(Icons.delete, color: Colors.white),
                                      onPressed: () async {
                                        final confirm = await showDialog<bool>(
                                          context: context,
                                          builder: (ctx) => AlertDialog(
                                            title: const Text('Delete Photo'),
                                            content: const Text('Are you sure you want to delete this photo?'),
                                            actions: [
                                              TextButton(
                                                onPressed: () => Navigator.pop(ctx, false),
                                                child: const Text('Cancel'),
                                              ),
                                              TextButton(
                                                onPressed: () => Navigator.pop(ctx, true),
                                                child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                              ),
                                            ],
                                          ),
                                        );
                                        if (confirm == true) {
                                          photoUrls.removeAt(index);
                                          await db.collection('jobs').doc(jobId).update({'photoUrls': photoUrls});
                                        }
                                      },
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.all(16.0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Main Card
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
                                child: Text(
                                  data['title'] ?? 'Untitled Job',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF2C3E50),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Builder(
                                builder: (context) {
                                  if (data['budgetType'] == 'Quote Needed') {
                                    return const Text(
                                      'Quote',
                                      style: TextStyle(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF27AE60),
                                      ),
                                    );
                                  }
                                  num budget = data['budgetAmount'] ?? 0;
                                  String formattedBudget = budget % 1 == 0 ? budget.toInt().toString() : budget.toStringAsFixed(2);
                                  return Text(
                                    "\$$formattedBudget",
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF27AE60),
                                    ),
                                  );
                                }
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Posted ${data['createdAt'] != null ? DateFormat('MMM d, yyyy').format((data['createdAt'] as Timestamp).toDate()) : ''}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                              Text(
                                data['budgetType'] ?? 'Fixed Price',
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
                          // Timing Row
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
                                    Text(
                                      data['timingWindow'] ?? 'Flexible',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Location Row
                          GuestBlurOverlay(
                            isGuest: isGuest,
                            child: Builder(
                              builder: (context) {
                                String locationText = "${data['city'] ?? ''}, ${data['state'] ?? ''} ${data['zip'] ?? ''}";
                                String distanceText = 'LOCATION';
                                
                                final jobLat = (data['latitude'] as num?)?.toDouble();
                                final jobLng = (data['longitude'] as num?)?.toDouble();
                                if (authProvider.latitude != null && authProvider.longitude != null && jobLat != null && jobLng != null) {
                                  final double distanceInMeters = Geolocator.distanceBetween(
                                    authProvider.latitude!,
                                    authProvider.longitude!,
                                    jobLat,
                                    jobLng,
                                  );
                                  final double distanceInMiles = distanceInMeters / 1609.34;
                                  distanceText = 'LOCATION · ${distanceInMiles.toStringAsFixed(1)} MILES AWAY';
                                }
                                return Row(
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
                                          Text(distanceText, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                                          const SizedBox(height: 2),
                                          Text(
                                            locationText,
                                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              }
                            ),
                          ),
                          const SizedBox(height: 24),
                          // Categories
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              Chip(
                                label: Text(
                                  data['category'] ?? 'General',
                                  style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.w600),
                                ),
                                backgroundColor: Colors.green.shade50,
                                side: BorderSide.none,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                              ),
                              ...subcategories.map(
                                (sub) => Chip(
                                  label: Text(
                                    sub,
                                    style: TextStyle(color: Colors.green.shade800, fontWeight: FontWeight.w600),
                                  ),
                                  backgroundColor: Colors.green.shade50,
                                  side: BorderSide.none,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Invite Banner
                    if (data['isPrivate'] == true && uid == data['invitedContractorId'])
                      Container(
                        margin: const EdgeInsets.only(bottom: 24),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7E6),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star_border, color: Color(0xFFD68B52)),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                "You have been exclusively invited to this Job!",
                                style: TextStyle(
                                  color: Color(0xFFD68B52),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                    // Host Profile
                    FutureBuilder<DocumentSnapshot>(
                      future: db.collection('users').doc(data['clientId']).get(),
                      builder: (context, userSnap) {
                        if (!userSnap.hasData || !userSnap.data!.exists) {
                          return const SizedBox.shrink();
                        }
                        final clientData = userSnap.data!.data() as Map<String, dynamic>;
                        final clientName = clientData['displayName'] ?? 'Client';
                        final clientRating = (clientData['clientRating'] as num?)?.toDouble() ?? (clientData['averageRating'] as num?)?.toDouble() ?? (clientData['rating'] as num?)?.toDouble() ?? 0.0;
                        final clientReviewCount = (clientData['clientReviewCount'] as num?)?.toInt() ?? (clientData['reviewCount'] as num?)?.toInt() ?? 0;
                        
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => UserReviewsScreen(
                                  userId: data['clientId'],
                                  userName: clientName,
                                  isForHost: true,
                                ),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: Colors.green.shade50,
                                backgroundImage: clientData['photoUrl'] != null ? NetworkImage(clientData['photoUrl']) : null,
                                child: clientData['photoUrl'] == null ? Icon(Icons.person, color: Colors.green.shade700) : null,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Posted by $clientName',
                                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: Color(0xFF2C3E50)),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        const Icon(Icons.star, color: Colors.grey, size: 14),
                                        const SizedBox(width: 4),
                                        Flexible(
                                          child: Text(
                                            '${clientRating.toStringAsFixed(1)} ($clientReviewCount reviews)',
                                            style: const TextStyle(color: Colors.grey, fontSize: 13),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
                              const SizedBox(width: 16),
                              if (data['preferredLanguages'] != null && (data['preferredLanguages'] as List).isNotEmpty)
                                Container(
                                  constraints: const BoxConstraints(maxWidth: 120),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      const Text('LANGUAGE', style: TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                                      Text(
                                        (data['preferredLanguages'] as List).join(', '),
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2C3E50)),
                                        textAlign: TextAlign.right,
                                        overflow: TextOverflow.ellipsis,
                                        maxLines: 2,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),

                    // Facebook Profile
                    Builder(
                      builder: (context) {
                        if (data['status'] != 'active' && data['status'] != 'completed') {
                          return const SizedBox.shrink();
                        }
                        String? targetUserId;
                        if (uid == data['clientId']) {
                          targetUserId = data['contractorId'] ?? data['assignedContractorId'];
                        } else if (uid == data['contractorId'] || uid == data['assignedContractorId']) {
                          targetUserId = data['clientId'];
                        }
                        
                        if (targetUserId == null || targetUserId.isEmpty) return const SizedBox.shrink();
                        
                        return FutureBuilder<DocumentSnapshot>(
                          future: db.collection('users').doc(targetUserId).get(),
                          builder: (context, userSnap) {
                            if (!userSnap.hasData || !userSnap.data!.exists) {
                              return const SizedBox.shrink();
                            }
                            final userData = userSnap.data!.data() as Map<String, dynamic>;
                            final fbUrl = (userData['facebookUrl'] ?? '').toString();
                            if (fbUrl.isEmpty) return const SizedBox.shrink();
                            
                            final String profileLabel = uid == data['clientId'] ? 'HELPER\'S FACEBOOK PROFILE' : 'HOST\'S FACEBOOK PROFILE';

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider()),
                                Container(
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF4F6F0),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Contact',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                          color: Color(0xFF2C3E50)
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      InkWell(
                                        onTap: () async {
                                          final cleanUrl = fbUrl.trim();
                                          final Uri url = Uri.parse(cleanUrl.startsWith('http') ? cleanUrl : 'https://$cleanUrl');
                                          if (await canLaunchUrl(url)) {
                                            await launchUrl(url, mode: LaunchMode.externalApplication);
                                          }
                                        },
                                        child: Row(
                                          children: [
                                            Icon(Icons.facebook, color: Colors.grey.shade600),
                                            const SizedBox(width: 16),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(profileLabel, style: const TextStyle(fontSize: 10, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    fbUrl,
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2C3E50)),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),

                    const Padding(padding: EdgeInsets.symmetric(vertical: 24), child: Divider()),

                    // Description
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
                              data['description'] ?? 'No description provided.',
                              style: TextStyle(fontSize: 16, height: 1.5, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
              if (data['isPrivate'] == true &&
                  uid == data['invitedContractorId'] &&
                  data['status'] == 'open')
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ElevatedButton(
                          onPressed: () async {
                            await db.collection('jobs').doc(jobId).update({
                              'status': 'active',
                              'assignedContractorId': uid,
                            });
                            if (context.mounted) {
                              Navigator.of(context).popUntil((route) => route.isFirst);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Accept Job',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () async {
                            await db.collection('jobs').doc(jobId).update({
                              'status': 'denied',
                            });
                            if (context.mounted) Navigator.pop(context);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            minimumSize: const Size.fromHeight(50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Reject Job',
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (data['status'] == 'active' &&
                  (uid == data['clientId'] ||
                      uid == data['assignedContractorId']))
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      children: [
                        if (data['clientReviewStatus'] != 'completed' &&
                            data['contractorReviewStatus'] != 'completed') ...[
                          OutlinedButton(
                            onPressed: () async {
                              await db.collection('jobs').doc(jobId).update({
                                'status': 'open',
                                'assignedContractorId': FieldValue.delete(),
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red,
                              side: const BorderSide(color: Colors.red),
                              minimumSize: const Size.fromHeight(56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const Text(
                              'Cancel Job',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              if (data['status'] == 'open' && data['isPrivate'] != true)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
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
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(56),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text('Sign Up to Apply', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        )
                      : (uid == data['clientId']
                          ? _buildApplicationsList(context, db, jobId)
                          : _buildApplyButton(context, db, uid, jobId, data)),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String title,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey.shade600, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: valueColor ?? Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewAction(
    BuildContext context,
    Map<String, dynamic> data,
    String uid,
    String jobId,
  ) {
    bool isClient = uid == data['clientId'];
    String reviewStatusField = isClient
        ? 'clientReviewStatus'
        : 'contractorReviewStatus';
    bool hasSubmittedReview = data[reviewStatusField] == 'completed';

    if (hasSubmittedReview) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: const Center(
              child: Text(
                'Awaiting Other Party\'s Review',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text(
              'Go Back',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF889B77),
              ),
            ),
          ),
        ],
      );
    } else {
      return ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => JobReviewScreen(
                jobId: jobId,
                jobData: data,
                isClient: isClient,
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 2,
        ),
        child: const Text(
          'Job Complete',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      );
    }
  }

  Widget _buildApplicationsList(
    BuildContext context,
    FirebaseFirestore db,
    String jobId,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Applicants',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        StreamBuilder<QuerySnapshot>(
          stream: db
              .collection('jobs')
              .doc(jobId)
              .collection('applications')
              .orderBy('appliedAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: const Center(
                  child: Text(
                    'No applicants yet.',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              );
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                final appDoc = snapshot.data!.docs[index];
                final appData = appDoc.data() as Map<String, dynamic>;
                final contractorId = appData['contractorId'];

                return FutureBuilder<DocumentSnapshot>(
                  future: db.collection('users').doc(contractorId).get(),
                  builder: (context, userSnapshot) {
                    if (userSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Card(
                        margin: EdgeInsets.only(bottom: 12),
                        child: ListTile(title: Text('Loading applicant...')),
                      );
                    }
                    if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
                      return const SizedBox.shrink();
                    }

                    final userData =
                        userSnapshot.data!.data() as Map<String, dynamic>;
                    final contractorName =
                        userData['name'] ??
                        appData['contractorName'] ??
                        'Contractor';
                    final averageRating =
                        (userData['averageRating'] as num?)?.toDouble() ?? 0.0;
                    final reviewCount =
                        (userData['reviewCount'] as num?)?.toInt() ?? 0;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 1,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Icon(
                            Icons.person,
                            color: Colors.blue.shade700,
                          ),
                        ),
                        title: Row(
                          children: [
                            Flexible(
                              child: Text(
                                contractorName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              Icons.star,
                              size: 16,
                              color: Colors.amber.shade600,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              reviewCount > 0
                                  ? '${averageRating.toStringAsFixed(1)} ($reviewCount)'
                                  : 'New',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          'Applied ${appData['appliedAt'] != null ? DateFormat('MMM d').format((appData['appliedAt'] as Timestamp).toDate()) : ''}',
                        ),
                        trailing: ElevatedButton(
                          onPressed: () async {
                            // Accept applicant
                            await db.collection('jobs').doc(jobId).update({
                              'status': 'active',
                              'assignedContractorId': appData['contractorId'],
                            });
                            // Create notification for accepted contractor
                            await db
                                .collection('users')
                                .doc(appData['contractorId'])
                                .collection('notifications')
                                .add({
                                  'title': 'Application Accepted!',
                                  'message':
                                      'You have been accepted for a job.',
                                  'type': 'job_accepted',
                                  'jobId': jobId,
                                  'read': false,
                                  'createdAt': FieldValue.serverTimestamp(),
                                });
                            
                            if (context.mounted) {
                              Navigator.of(context).popUntil((route) => route.isFirst);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Accept'),
                        ),
                        onTap: () async {
                          // Navigate to contractor profile
                          final userDoc = await db
                              .collection('users')
                              .doc(appData['contractorId'])
                              .get();
                          if (userDoc.exists && context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => HelperDetailScreen(
                                  helperId: userDoc.id,
                                  helperData:
                                      userDoc.data() as Map<String, dynamic>,
                                  jobId: jobId,
                                  applications: snapshot.data!.docs,
                                  currentAppIndex: index,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildApplyButton(
    BuildContext context,
    FirebaseFirestore db,
    String uid,
    String jobId,
    Map<String, dynamic> jobData,
  ) {
    return StreamBuilder<DocumentSnapshot>(
      stream: db
          .collection('jobs')
          .doc(jobId)
          .collection('applications')
          .doc(uid)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final hasApplied = snapshot.hasData && snapshot.data!.exists;

        if (hasApplied) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: const Center(
                  child: Text(
                    '✓ You have applied for this job',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () async {
                  // Withdraw application
                  await db
                      .collection('jobs')
                      .doc(jobId)
                      .collection('applications')
                      .doc(uid)
                      .delete();
                  await db.collection('jobs').doc(jobId).update({
                    'appliedContractorIds': FieldValue.arrayRemove([uid]),
                  });
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Withdraw Application', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ],
          );
        }

        final authProvider = Provider.of<AuthProvider>(
          context,
          listen: false,
        );
        final preferredGender = jobData['preferredGender'] as String?;
        final helperGender = authProvider.gender;

        if (preferredGender != null && preferredGender != 'Either') {
          if (helperGender != null && helperGender != preferredGender) {
            return Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Center(
                child: Text(
                  'This job requires a $preferredGender helper',
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }
        }

        return ElevatedButton(
          onPressed: () async {
            final authProvider = Provider.of<AuthProvider>(
              context,
              listen: false,
            );
            final contractorName =
                authProvider.user?.displayName ?? 'Contractor';

            // Check if user is suspended
            final userDoc = await db.collection('users').doc(uid).get();
            if (userDoc.exists && userDoc.data()?['status'] == 'suspended') {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your account is suspended. You cannot apply to jobs.')));
              }
              return;
            }

            // Write to applications subcollection
            await db
                .collection('jobs')
                .doc(jobId)
                .collection('applications')
                .doc(uid)
                .set({
                  'contractorId': uid,
                  'contractorName': contractorName,
                  'status': 'pending',
                  'appliedAt': FieldValue.serverTimestamp(),
                });

            // Update the job document to include this contractor in the applied list
            await db.collection('jobs').doc(jobId).update({
              'appliedContractorIds': FieldValue.arrayUnion([uid]),
            });

            // Notify Client
            await db
                .collection('users')
                .doc(jobData['clientId'])
                .collection('notifications')
                .add({
                  'title': 'New Applicant',
                  'message':
                      '$contractorName applied to your job: ${jobData['title'] ?? 'Untitled'}',
                  'type': 'new_application',
                  'jobId': jobId,
                  'read': false,
                  'createdAt': FieldValue.serverTimestamp(),
                });

            if (context.mounted) Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(56),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 2,
          ),
          child: const Text(
            'Apply for Job',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        );
      },
    );
  }
}
