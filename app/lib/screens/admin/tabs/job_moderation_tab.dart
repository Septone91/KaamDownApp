import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class JobModerationTab extends StatefulWidget {
  const JobModerationTab({super.key});

  @override
  State<JobModerationTab> createState() => _JobModerationTabState();
}

class _JobModerationTabState extends State<JobModerationTab> {
  String _searchQuery = "";
  String _statusFilter = "All";

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search and Filter Bar
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Search by Title, Category, or Host',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _statusFilter,
                decoration: const InputDecoration(
                  labelText: 'Job Status',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(value: 'All', child: Text('All Status')),
                  DropdownMenuItem(value: 'open', child: Text('Open')),
                  DropdownMenuItem(value: 'active', child: Text('Active (In Progress)')),
                  DropdownMenuItem(value: 'completed', child: Text('Completed')),
                  DropdownMenuItem(value: 'suspended', child: Text('Suspended')),
                  DropdownMenuItem(value: 'pending', child: Text('Pending')),
                ],
                onChanged: (value) => setState(() => _statusFilter = value!),
              ),
            ],
          ),
        ),
        
        // Results List
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('jobs').orderBy('createdAt', descending: true).snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
              
              var docs = snapshot.data!.docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final title = (data['title'] ?? '').toString().toLowerCase();
                final category = (data['category'] ?? '').toString().toLowerCase();
                final posterName = (data['employerName'] ?? '').toString().toLowerCase();
                final posterEmail = (data['employerEmail'] ?? '').toString().toLowerCase();
                final description = (data['description'] ?? '').toString().toLowerCase();
                final status = data['status'] ?? 'open'; // Typically open, active, pending, suspended

                // Search query match
                bool matchesSearch = title.contains(_searchQuery) || 
                                     category.contains(_searchQuery) || 
                                     posterName.contains(_searchQuery) || 
                                     posterEmail.contains(_searchQuery) ||
                                     description.contains(_searchQuery);
                
                // Status match
                bool matchesStatus = _statusFilter == 'All' || status == _statusFilter;

                return matchesSearch && matchesStatus;
              }).toList();

              if (docs.isEmpty) {
                return const Center(child: Text("No jobs found matching filters."));
              }

              return ListView.builder(
                itemCount: docs.length,
                padding: const EdgeInsets.only(bottom: 16),
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final title = data['title'] ?? 'No Title';
                  final posterName = data['employerName'] ?? 'Unknown Host';
                  final status = data['status'] ?? 'open';
                  final views = data['views'] ?? 0; // Placeholder if not existing
                  final isFlagged = data['flagged'] == true; // Placeholder for reports
                  
                  String datePosted = 'Unknown date';
                  if (data['createdAt'] != null) {
                    final timestamp = data['createdAt'] as Timestamp;
                    datePosted = DateFormat.yMMMd().format(timestamp.toDate());
                  }

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: isFlagged 
                          ? const BorderSide(color: Colors.red, width: 2) 
                          : BorderSide.none,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  title,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.grey[200],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  status.toString().toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[800],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text('Posted by: $posterName', style: TextStyle(color: Colors.grey[700])),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text(datePosted, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                              const SizedBox(width: 16),
                              Icon(Icons.visibility, size: 14, color: Colors.grey[600]),
                              const SizedBox(width: 4),
                              Text('$views views', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                // TODO: Navigate to job details/moderation view
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Review feature coming soon')),
                                );
                              },
                              icon: Icon(isFlagged ? Icons.warning_amber_rounded : Icons.remove_red_eye),
                              label: Text(isFlagged ? 'Review Moderation' : 'Review Details'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isFlagged ? Colors.red : const Color(0xFF2D3142),
                                foregroundColor: Colors.white,
                                visualDensity: VisualDensity.compact,
                              ),
                            ),
                          ),
                        ],
                      ),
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
