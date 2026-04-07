import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/screens/jobs/job_detail_screen.dart';

class ContractorMarketTab extends StatefulWidget {
  const ContractorMarketTab({super.key});

  @override
  State<ContractorMarketTab> createState() => _ContractorMarketTabState();
}

class _ContractorMarketTabState extends State<ContractorMarketTab> {
  Future<QuerySnapshot>? _jobsFuture;

  @override
  void initState() {
    super.initState();
    // Use addPostFrameCallback to properly access Provider during layout initialization
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchJobs();
    });
  }

  void _fetchJobs() {
    if (!mounted) return;
    setState(() {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final skills = authProvider.skills.isNotEmpty ? authProvider.skills.take(10).toList() : ['General'];
      
      _jobsFuture = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: 'default')
          .collection('jobs')
          .where('status', isEqualTo: 'open')
          .where('category', whereIn: skills)
          .get();
    });
  }

  Color _getStatusColor(String? status) {
    if (status == 'active') return Colors.blue;
    if (status == 'complete') return Colors.green;
    return Colors.orange; // open
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Colors.transparent, // Keeps the underlying tab background
      floatingActionButton: FloatingActionButton(
        onPressed: _fetchJobs,
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Available Jobs',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    const Text('Available Now'),
                    Switch(
                      value: authProvider.isAvailable,
                      onChanged: (val) {
                        authProvider.toggleAvailability(val);
                      },
                      activeColor: Theme.of(context).primaryColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                _fetchJobs();
              },
              child: FutureBuilder<QuerySnapshot>(
                future: _jobsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: \${snapshot.error}'));
                  }
                  
                  final docs = snapshot.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return ListView(
                      children: [
                        SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                        Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade400),
                              const SizedBox(height: 16),
                              Text(
                                'No matching jobs right now.',
                                style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 8.0, bottom: 80.0), // Padding for FAB
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      return InkWell(
                        borderRadius: BorderRadius.circular(12),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => JobDetailScreen(jobId: docs[index].id),
                            ),
                          );
                        },
                        child: Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 2,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                                        data['title'] ?? 'Untitled Job',
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(data['status']).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        (data['status'] as String? ?? 'open').toUpperCase(),
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: _getStatusColor(data['status']),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(data['category'] ?? 'General', style: TextStyle(color: Colors.grey.shade700, fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text(
                                  "${data['city'] ?? ''}, ${data['state'] ?? ''} - Budget: ${data['budgetAmount'] != null ? '\$' + data['budgetAmount'].toString() : data['budgetType'] ?? 'Quote'}", 
                                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13)
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
