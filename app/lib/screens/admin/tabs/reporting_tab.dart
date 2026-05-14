import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../report_details_screen.dart';

class ReportingTab extends StatelessWidget {
  const ReportingTab({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('reports').orderBy('createdAt', descending: false).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
           return const Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
           return const Center(child: Text("Error loading reports or collection doesn't exist yet."));
        }

        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return const Center(child: Text("No reports found."));
        }

        return ListView.builder(
          itemCount: docs.length,
          padding: const EdgeInsets.all(16),
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final reason = data['reason'] ?? 'No reason provided';
            final reporter = data['reporterEmail'] ?? 'Unknown Reporter';
            final targetType = data['targetType'] ?? 'user'; // 'user' or 'job'
            final status = data['status'] ?? 'pending';
            
            String dateReported = 'Unknown date';
            if (data['createdAt'] != null) {
              final timestamp = data['createdAt'] as Timestamp;
              dateReported = DateFormat.yMMMd().format(timestamp.toDate());
            }

            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              elevation: 2,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: targetType == 'job' ? Colors.blueGrey : Colors.deepOrange,
                  child: Icon(targetType == 'job' ? Icons.work : Icons.person, color: Colors.white),
                ),
                title: Text('Reason: $reason', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text('Reported by: $reporter'),
                    Text('Date: $dateReported'),
                  ],
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: status == 'pending' ? Colors.red[100] : Colors.green[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.toString().toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      color: status == 'pending' ? Colors.red[800] : Colors.green[800],
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ReportDetailsScreen(
                        reportId: docs[index].id,
                        reportData: data,
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
