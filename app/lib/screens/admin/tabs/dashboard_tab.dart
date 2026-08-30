import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardTab extends StatefulWidget {
  const DashboardTab({super.key});

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  int totalUsers = 0;
  int activeJobs = 0;
  int openJobs = 0;
  int submittedReviews = 0;
  int pendingReports = 0;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    try {
      final db = FirebaseFirestore.instance;

      // Fetch Total Users
      final usersCount = await db.collection('users').count().get();
      
      // Fetch Jobs
      final activeJobsQuery = await db.collection('jobs').where('status', isEqualTo: 'active').count().get();
      final openJobsQuery = await db.collection('jobs').where('status', isEqualTo: 'open').count().get();
      
      // Fetch Reviews (query jobs where status is 'completed' and isReviewed is true)
      final reviewsCount = await db.collection('jobs')
          .where('status', isEqualTo: 'completed')
          .where('isReviewed', isEqualTo: true)
          .count()
          .get();
      
      // Fetch Pending Reports (assuming 'reports' collection exists and has a 'status' field, or just count all reports)
      final reportsCount = await db.collection('reports').where('status', isEqualTo: 'pending').count().get();
      // If the field doesn't exist, this might return 0, which is fine for a placeholder.

      if (mounted) {
        setState(() {
          totalUsers = usersCount.count ?? 0;
          activeJobs = activeJobsQuery.count ?? 0;
          openJobs = openJobsQuery.count ?? 0;
          submittedReviews = reviewsCount.count ?? 0;
          pendingReports = reportsCount.count ?? 0;
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching dashboard data: $e");
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  Widget _buildStatCard(String title, String value, IconData icon, {Color? backgroundColor, Color? textColor}) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: backgroundColor ?? Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: textColor ?? const Color(0xFF2D3142)),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textColor ?? const Color(0xFF2D3142)),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: textColor != null ? textColor.withOpacity(0.9) : Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _fetchDashboardData,
      child: GridView.count(
        crossAxisCount: 2,
        childAspectRatio: 1.4,
        padding: const EdgeInsets.all(16),
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        children: [
          _buildStatCard('Total Users', totalUsers.toString(), Icons.people_outline),
          _buildStatCard('Active Jobs', activeJobs.toString(), Icons.work_outline),
          _buildStatCard('Open Jobs', openJobs.toString(), Icons.lock_open),
          _buildStatCard('Submitted Reviews', submittedReviews.toString(), Icons.star_border),
          _buildStatCard(
            'Pending Reports', 
            pendingReports.toString(), 
            Icons.warning_amber_rounded,
            backgroundColor: const Color(0xFFFFEAEA), // Light red contrasting background
            textColor: const Color(0xFFD32F2F), // Darker red text
          ),
        ],
      ),
    );
  }
}
