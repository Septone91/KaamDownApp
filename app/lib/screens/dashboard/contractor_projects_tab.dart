import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/screens/jobs/job_detail_screen.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:app/services/tour_keys.dart';
import 'package:app/services/tour_service.dart';
import 'package:app/l10n/app_localizations.dart';

class ContractorProjectsTab extends StatefulWidget {
  const ContractorProjectsTab({super.key});

  @override
  State<ContractorProjectsTab> createState() => _ContractorProjectsTabState();
}

class _ContractorProjectsTabState extends State<ContractorProjectsTab> {
  int _selectedSegment = 0; // 0 = Applied, 1 = Active, 2 = History

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final String uid = authProvider.user?.uid ?? '';

    // We build the query dynamically because the field we filter on changes
    // based on whether they are just invited/applied or actually assigned.
    Query query = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)').collection('jobs');
    
    if (_selectedSegment == 0) {
      // Applied / Invited
      query = query
          .where(Filter.or(
            Filter('invitedContractorId', isEqualTo: uid),
            Filter('appliedContractorIds', arrayContains: uid),
          ))
          .where('status', isEqualTo: 'open');
    } else if (_selectedSegment == 1) {
      // Active
      query = query
          .where('assignedContractorId', isEqualTo: uid)
          .where('status', isEqualTo: 'active');
    } else if (_selectedSegment == 2) {
      // History
      query = query
          .where('assignedContractorId', isEqualTo: uid)
          .where(Filter.or(
            Filter('status', isEqualTo: 'completed'),
            Filter('contractorReviewStatus', isEqualTo: 'completed'),
          ));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Showcase(
                  key: TourKeys.helperProjectsInvited,
                  title: AppLocalizations.of(context)!.helperTour6Title,
                  description: AppLocalizations.of(context)!.helperTour6Body,
                  child: _buildSegment(0, 'Invited / Applied'),
                ),
                Showcase(
                  key: TourKeys.helperProjectsActive,
                  title: AppLocalizations.of(context)!.helperTour7Title,
                  description: AppLocalizations.of(context)!.helperTour7Body,
                  child: _buildSegment(1, 'Active'),
                ),
                _buildSegment(2, 'History'),
              ],
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: query.snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              }
              var docs = snapshot.data?.docs ?? [];
              
              if (_selectedSegment == 1) {
                docs = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return data['contractorReviewStatus'] != 'completed';
                }).toList();
              }

              bool isMock = false;
              if (docs.isEmpty) {
                final userId = Provider.of<AuthProvider>(context, listen: false).user?.uid;
                if (userId != null && !TourService.hasSeenHelperProjectsTourSync(userId)) {
                  isMock = true;
                }
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: isMock ? 1 : docs.length,
                itemBuilder: (context, index) {
                  final data = isMock
                      ? {
                          'title': 'Mock Job for Tutorial',
                          'status': _selectedSegment == 0 ? 'open' : _selectedSegment == 1 ? 'active' : 'completed',
                          'category': 'General',
                          'city': 'New York',
                          'state': 'NY'
                        }
                      : docs[index].data() as Map<String, dynamic>;
                  final docId = isMock ? 'mock_job_id' : docs[index].id;

                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      if (isMock) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This is a mock job for the tutorial!')));
                        return;
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => JobDetailScreen(jobId: docId),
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
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(data['status']).withValues(alpha: 0.1),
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
                            Text(data['category'] ?? 'General', style: TextStyle(color: Colors.grey.shade700)),
                            const SizedBox(height: 4),
                            Text(
                              "${data['city'] ?? ''}, ${data['state'] ?? ''}", 
                              style: TextStyle(color: Colors.grey.shade500, fontSize: 13)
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
      ],
    );
  }

  Color _getStatusColor(String? status) {
    if (status == 'active') return Colors.blue;
    if (status == 'completed') return Colors.green;
    if (status == 'denied') return Colors.red;
    return Colors.orange; // open
  }

  Widget _buildSegment(int index, String title) {
    final bool isSelected = _selectedSegment == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedSegment = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            boxShadow: isSelected
                ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))]
                : [],
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }
}
