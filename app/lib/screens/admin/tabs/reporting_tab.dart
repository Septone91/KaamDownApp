import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../report_details_screen.dart';

class ReportingTab extends StatefulWidget {
  const ReportingTab({super.key});

  @override
  State<ReportingTab> createState() => _ReportingTabState();
}

class _ReportingTabState extends State<ReportingTab> {
  String _statusFilter = 'All';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: DropdownButtonFormField<String>(
            value: _statusFilter,
            decoration: const InputDecoration(
              labelText: 'Filter by Status',
              border: OutlineInputBorder(),
              isDense: true,
            ),
            items: const [
              DropdownMenuItem(value: 'All', child: Text('All')),
              DropdownMenuItem(value: 'new', child: Text('New')),
              DropdownMenuItem(value: 'pending', child: Text('Pending (User Responded)')),
              DropdownMenuItem(value: 'suspended', child: Text('Suspended')),
              DropdownMenuItem(value: 'resolved', child: Text('Resolved')),
            ],
            onChanged: (value) => setState(() => _statusFilter = value!),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('reports').orderBy('createdAt', descending: false).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                 return const Center(child: CircularProgressIndicator());
              }
              
              if (snapshot.hasError) {
                 return const Center(child: Text("Error loading reports or collection doesn't exist yet."));
              }

              final allDocs = snapshot.data?.docs ?? [];
              final docs = allDocs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final status = data['status'] ?? 'new';
                return _statusFilter == 'All' || status == _statusFilter;
              }).toList();

              if (docs.isEmpty) {
                return const Center(child: Text("No reports found matching criteria."));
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

            Color getStatusColor(String status) {
              switch (status) {
                case 'new': return Colors.red[100]!;
                case 'pending': return Colors.orange[100]!;
                case 'suspended': return Colors.grey[300]!;
                case 'resolved': return Colors.green[100]!;
                default: return Colors.blue[100]!;
              }
            }
            Color getStatusTextColor(String status) {
              switch (status) {
                case 'new': return Colors.red[800]!;
                case 'pending': return Colors.orange[800]!;
                case 'suspended': return Colors.grey[800]!;
                case 'resolved': return Colors.green[800]!;
                default: return Colors.blue[800]!;
              }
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
                    color: getStatusColor(status),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    status.toString().toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      color: getStatusTextColor(status),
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
          ),
        ),
      ],
    );
  }
}
