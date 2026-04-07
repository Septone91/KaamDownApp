import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:app/screens/jobs/create_job_post_screen.dart';

class JobDetailScreen extends StatelessWidget {
  final String jobId;

  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context) {
    final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'default');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Details'),
      ),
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
          final List<String> photoUrls = data['photoUrls'] != null ? List<String>.from(data['photoUrls']) : [];
          final List<String> subcategories = data['subcategories'] != null ? List<String>.from(data['subcategories']) : [];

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
                          child: Text(
                            data['title'] ?? 'Untitled Job',
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                        ),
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
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Text(
                        data['category'] ?? 'General',
                        style: TextStyle(color: Colors.blue.shade800, fontWeight: FontWeight.bold),
                      ),
                    ),
                    if (subcategories.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: subcategories.map((sub) => Chip(
                          label: Text(sub, style: const TextStyle(fontSize: 12)),
                          backgroundColor: Colors.grey.shade100,
                          side: BorderSide(color: Colors.grey.shade300),
                        )).toList(),
                      ),
                    ],
                    const SizedBox(height: 24),
                    _buildDetailRow(Icons.location_on, 'Location', "${data['city'] ?? ''}, ${data['state'] ?? ''} ${data['zip'] ?? ''}"),
                    const SizedBox(height: 16),
                    _buildDetailRow(Icons.access_time, 'Timing', data['timingWindow'] ?? 'Flexible'),
                    const SizedBox(height: 16),
                    _buildDetailRow(Icons.attach_money, 'Budget', data['budgetType'] == 'Quote Needed' ? 'Quote Needed' : "${data['budgetAmount'] ?? 0} (${data['budgetType'] ?? ''})"),
                    const SizedBox(height: 32),
                    const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(
                      data['description'] ?? 'No description provided.',
                      style: const TextStyle(fontSize: 15, height: 1.5),
                    ),
                  ]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.grey.shade600, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }
}
