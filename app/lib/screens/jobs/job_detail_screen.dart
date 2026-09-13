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

    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: db.collection('jobs').doc(jobId).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: \${snapshot.error}'));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('Job not found or deleted.'));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final List<String> photoUrls = data['photoUrls'] != null
              ? List<String>.from(data['photoUrls'])
              : [];
          final List<String> subcategories = data['subcategories'] != null
              ? List<String>.from(data['subcategories'])
              : [];

          return CustomScrollView(
            slivers: [
              if (photoUrls.isNotEmpty)
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 250,
                    child: PageView.builder(
                      itemCount: photoUrls.length,
                      itemBuilder: (context, index) {
                        return Container(
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: FileImage(File(photoUrls[index])),
                              fit: BoxFit.cover,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.all(24.0),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                data['title'] ?? 'Untitled Job',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (data['createdAt'] != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4.0),
                                  child: Text(
                                    'Posted ${DateFormat('MMM d, yyyy').format((data['createdAt'] as Timestamp).toDate())}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (uid == data['clientId'] &&
                            data['status'] != 'completed' &&
                            data['status'] != 'archived' &&
                            data['clientReviewStatus'] != 'completed' &&
                            data['contractorReviewStatus'] != 'completed')
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.blueAccent,
                                ),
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
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.redAccent,
                                ),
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
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Text(
                        data['category'] ?? 'General',
                        style: TextStyle(
                          color: Colors.blue.shade800,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (uid != data['clientId']) ...[
                      const SizedBox(height: 16),
                      FutureBuilder<DocumentSnapshot>(
                        future: db
                            .collection('users')
                            .doc(data['clientId'])
                            .get(),
                        builder: (context, userSnapshot) {
                          if (userSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: const Center(
                                child: SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                            );
                          }
                          if (!userSnapshot.hasData ||
                              !userSnapshot.data!.exists) {
                            return const SizedBox.shrink();
                          }
                          final clientData =
                              userSnapshot.data!.data() as Map<String, dynamic>;
                          final clientName =
                              clientData['displayName'] ?? 'Client';
                          final clientRating =
                              (clientData['rating'] ?? 0.0) as double;
                          final clientReviewCount =
                              clientData['reviewCount'] ?? 0;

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
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor: Colors.blue.shade100,
                                    backgroundImage:
                                        clientData['photoUrl'] != null
                                        ? NetworkImage(clientData['photoUrl'])
                                        : null,
                                    child: clientData['photoUrl'] == null
                                        ? Icon(
                                            Icons.person,
                                            color: Colors.blue.shade800,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Posted by $clientName',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.star,
                                              color: Colors.amber,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${clientRating.toStringAsFixed(1)} ($clientReviewCount reviews)',
                                              style: TextStyle(
                                                color: Colors.grey.shade700,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey.shade400,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                    if (data['isPrivate'] == true &&
                        data['invitedContractorId'] != null) ...[
                      const SizedBox(height: 16),
                      if (uid == data['clientId'])
                        InkWell(
                          onTap: () async {
                            final userDoc =
                                await FirebaseFirestore.instanceFor(
                                      app: Firebase.app(),
                                      databaseId: '(default)',
                                    )
                                    .collection('users')
                                    .doc(data['invitedContractorId'])
                                    .get();
                            if (userDoc.exists && context.mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => HelperDetailScreen(
                                    helperId: userDoc.id,
                                    helperData:
                                        userDoc.data() as Map<String, dynamic>,
                                  ),
                                ),
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.amber.shade200),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.person,
                                  color: Colors.amber.shade700,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    "Private Job for ${data['invitedContractorName'] ?? 'Contractor'}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.amber.shade900,
                                    ),
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 14,
                                  color: Colors.amber.shade700,
                                ),
                              ],
                            ),
                          ),
                        )
                      else if (uid == data['invitedContractorId'])
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.amber.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.star, color: Colors.amber.shade700),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  "✨ You have been exclusively invited to this Job!",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber.shade900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                    if (subcategories.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: subcategories
                            .map(
                              (sub) => Chip(
                                label: Text(
                                  sub,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                backgroundColor: Colors.grey.shade100,
                                side: BorderSide(color: Colors.grey.shade300),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Builder(
                      builder: (context) {
                        String locationText = "${data['city'] ?? ''}, ${data['state'] ?? ''} ${data['zip'] ?? ''}";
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
                          locationText += ' (${distanceInMiles.toStringAsFixed(1)} miles away)';
                        }
                        return _buildDetailRow(
                          Icons.location_on,
                          'Location',
                          locationText,
                        );
                      }
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow(
                      Icons.access_time,
                      'Timing',
                      data['timingWindow'] ?? 'Flexible',
                    ),
                    const SizedBox(height: 16),
                    _buildDetailRow(
                      Icons.attach_money,
                      'Budget',
                      data['budgetType'] == 'Quote Needed'
                          ? 'Quote Needed'
                          : "${data['budgetAmount'] ?? 0} (${data['budgetType'] ?? ''})",
                    ),
                    if (data['preferredLanguages'] != null && (data['preferredLanguages'] as List).isNotEmpty) ...[
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        Icons.language,
                        'Language Preference',
                        (data['preferredLanguages'] as List).join(', '),
                      ),
                    ],
                    if (data['preferredGender'] != null && data['preferredGender'] != 'Either') ...[
                      const SizedBox(height: 16),
                      _buildDetailRow(
                        data['preferredGender'] == 'Male' ? Icons.male : (data['preferredGender'] == 'Female' ? Icons.female : Icons.people),
                        'Gender Preference',
                        data['preferredGender'],
                      ),
                    ],
                    const SizedBox(height: 32),
                    if (data['status'] == 'active' &&
                        (uid == data['clientId'] ||
                            uid == data['assignedContractorId'])) ...[
                      const Text(
                        'Contact Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      FutureBuilder<DocumentSnapshot>(
                        future: db
                            .collection('users')
                            .doc(
                              (uid == data['clientId']
                                      ? data['assignedContractorId']
                                      : data['clientId']) ??
                                  'unknown',
                            )
                            .get(),
                        builder: (context, userSnap) {
                          if (userSnap.connectionState ==
                              ConnectionState.waiting) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 8.0),
                              child: LinearProgressIndicator(),
                            );
                          }
                          if (!userSnap.hasData || !userSnap.data!.exists) {
                            return const Text(
                              'Could not load user contact info.',
                            );
                          }
                          final userData =
                              userSnap.data!.data() as Map<String, dynamic>;
                          final fbUrl = (userData['facebookUrl'] ?? '').toString();
                          final isFbVerified = userData['isFacebookVerified'] == true;
                          final name = userData['name'] ?? 'User';
                          final isClient = uid != data['clientId'];

                          if (!isFbVerified && fbUrl.isEmpty) {
                            return _buildDetailRow(
                              Icons.facebook,
                              '$name\'s Facebook Profile',
                              isClient ? 'Client has not verified their Facebook profile.' : 'Contractor has not verified their Facebook profile.',
                              valueColor: Colors.redAccent,
                            );
                          }

                          return InkWell(
                            onTap: () async {
                              if (fbUrl.isNotEmpty) {
                                final cleanUrl = fbUrl.trim();
                                final Uri url = Uri.parse(
                                  cleanUrl.startsWith('http')
                                      ? cleanUrl
                                      : 'https://$cleanUrl',
                                );
                                if (await canLaunchUrl(url)) {
                                  await launchUrl(
                                    url,
                                    mode: LaunchMode.externalApplication,
                                  );
                                }
                              }
                            },
                            child: _buildDetailRow(
                              Icons.facebook,
                              '$name\'s Facebook Profile',
                              fbUrl.isNotEmpty ? fbUrl : 'Verified via Facebook',
                              valueColor: Colors.blueAccent,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 32),
                    ],
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      data['description'] ?? 'No description provided.',
                      style: const TextStyle(fontSize: 15, height: 1.5),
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
                            if (context.mounted) Navigator.pop(context);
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
                        _buildReviewAction(context, data, uid, jobId),
                        if (data['clientReviewStatus'] != 'completed' &&
                            data['contractorReviewStatus'] != 'completed') ...[
                          const SizedBox(height: 16),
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
                              'Cancel Agreement',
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
                    child: uid == data['clientId']
                        ? _buildApplicationsList(context, db, jobId)
                        : _buildApplyButton(context, db, uid, jobId, data),
                  ),
                ),
            ],
          );
        },
      ),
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
      return Container(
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
          return Container(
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
          );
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
