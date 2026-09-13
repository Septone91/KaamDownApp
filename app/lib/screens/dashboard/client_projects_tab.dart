import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/screens/jobs/create_job_post_screen.dart';
import 'package:app/screens/jobs/job_detail_screen.dart';
import 'package:app/services/job_draft_service.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:app/services/tour_keys.dart';
import 'package:app/services/tour_service.dart';
import 'package:app/l10n/app_localizations.dart';

class ClientProjectsTab extends StatefulWidget {
  const ClientProjectsTab({super.key});

  @override
  State<ClientProjectsTab> createState() => _ClientProjectsTabState();
}

class _ClientProjectsTabState extends State<ClientProjectsTab> {
  int _selectedSegment = 0; // 0 = Open Posts, 1 = Active Jobs, 2 = Job History
  DraftJob? _localDraft;
  final JobDraftService _draftService = JobDraftService();

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    final draft = await _draftService.loadDraft();
    setState(() {
      _localDraft = draft;
    });
  }

  void _routeToCreateJob() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateJobPostScreen()),
    );
    _loadDraft(); // refresh draft after returning
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final String uid = authProvider.user?.uid ?? '';

    List<String> statusFilters = ['open', 'denied'];
    if (_selectedSegment == 1) statusFilters = ['active'];
    if (_selectedSegment == 2) statusFilters = ['completed'];

    Query query = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)')
        .collection('jobs')
        .where('clientId', isEqualTo: uid);

    if (_selectedSegment == 2) {
      query = query.where(Filter.or(
        Filter('status', isEqualTo: 'completed'),
        Filter('clientReviewStatus', isEqualTo: 'completed'),
      ));
    } else {
      query = query.where('status', whereIn: statusFilters);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your Projects',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Showcase(
                key: TourKeys.hostCreateJob,
                title: AppLocalizations.of(context)!.hostTour5Title,
                description: AppLocalizations.of(context)!.hostTour5Body,
                child: ElevatedButton.icon(
                  onPressed: _routeToCreateJob,
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text('Create Job Post'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 2,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Showcase(
            key: TourKeys.hostProjectsTabs,
            title: AppLocalizations.of(context)!.hostTour6Title,
            description: AppLocalizations.of(context)!.hostTour6Body,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Showcase(
                    key: TourKeys.hostOpenPosts,
                    title: AppLocalizations.of(context)!.hostTour7Title,
                    description: AppLocalizations.of(context)!.hostTour7Body,
                    child: _buildSegment(0, 'Open Posts'),
                  ),
                  _buildSegment(1, 'Active Jobs'),
                  _buildSegment(2, 'Job History'),
                ],
              ),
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
                  return data['clientReviewStatus'] != 'completed';
                }).toList();
              }
              
              bool isMock = false;
              if (docs.isEmpty && (_selectedSegment != 0 || _localDraft == null)) {
                final userId = Provider.of<AuthProvider>(context, listen: false).user?.uid;
                if (userId != null && !TourService.hasSeenHostProjectsTourSync(userId)) {
                  isMock = true;
                }
              }
              
              int itemCount = isMock ? 1 : docs.length;
              if (_selectedSegment == 0 && _localDraft != null) {
                itemCount += 1; // Add 1 for the draft
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16.0),
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  // Handle draft item
                  if (_selectedSegment == 0 && _localDraft != null) {
                    if (index == 0) {
                      return _buildDraftCard();
                    }
                    index -= 1; // offset for the rest
                  }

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

                  Widget card = InkWell(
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
                                if (data['status'] == 'denied') ...[
                                  const SizedBox(width: 8),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: () async {
                                      if (isMock) return;
                                      await FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)')
                                          .collection('jobs')
                                          .doc(docId)
                                          .update({'status': 'archived'});
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.grey.shade100,
                                      ),
                                      child: const Icon(Icons.close, size: 16, color: Colors.grey),
                                    ),
                                  ),
                                ],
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
                  
                  return card;
                },
              );
            },
          ),
        ),
      ],
    );
  }

    Color _getStatusColor(String? status) {
    if (status == 'denied') return Colors.red;
    if (status == 'active') return Colors.blue;
    if (status == 'completed') return Colors.green;
    return Colors.orange; // open
  }

  Widget _buildDraftCard() {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: _routeToCreateJob,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.orange.shade200, width: 1),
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
                      (_localDraft?.title?.isNotEmpty == true) ? _localDraft!.title! : 'Untitled Draft',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'DRAFT',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () async {
                      await _draftService.clearDraft();
                      _loadDraft();
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.grey.shade100),
                      child: const Icon(Icons.delete, size: 16, color: Colors.red),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text('Resume finishing your job post.', style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
        ),
      ),
    );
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
