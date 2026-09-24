import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/intl.dart';

class UserReviewsScreen extends StatefulWidget {
  final String userId;
  final String userName;
  final bool isForHost;

  const UserReviewsScreen({
    super.key,
    required this.userId,
    required this.userName,
    required this.isForHost,
  });

  @override
  State<UserReviewsScreen> createState() => _UserReviewsScreenState();
}

class _UserReviewsScreenState extends State<UserReviewsScreen> {
  late Future<List<Map<String, dynamic>>> _reviewsFuture;

  @override
  void initState() {
    super.initState();
    _reviewsFuture = _fetchReviews();
  }

  Future<List<Map<String, dynamic>>> _fetchReviews() async {
    final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)');
    final snapshot = await db
        .collection('reviews')
        .where('revieweeId', isEqualTo: widget.userId)
        .orderBy('createdAt', descending: true)
        .get();

    final docs = snapshot.docs.map((doc) => doc.data()).toList();
    return docs.where((data) {
      final isClientReviewing = data['isClientReviewingContractor'] as bool? ?? false;
      return isClientReviewing == !widget.isForHost;
    }).toList();
  }

  Map<String, double> _calculateAverages(List<Map<String, dynamic>> reviews) {
    if (reviews.isEmpty) return {};

    final Map<String, double> sums = {};
    final Map<String, int> counts = {};

    for (var review in reviews) {
      final ratings = review['ratings'] as Map<String, dynamic>? ?? {};
      ratings.forEach((key, value) {
        final val = (value as num).toDouble();
        sums[key] = (sums[key] ?? 0.0) + val;
        counts[key] = (counts[key] ?? 0) + 1;
      });
    }

    final Map<String, double> averages = {};
    sums.forEach((key, sum) {
      averages[key] = sum / counts[key]!;
    });

    return averages;
  }

  double _calculateOverallAverage(Map<String, double> averages) {
    if (averages.isEmpty) return 0.0;
    double sum = 0.0;
    for (var avg in averages.values) {
      sum += avg;
    }
    return sum / averages.length;
  }

  void _showRatingNotes() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Container(
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About Ratings & Reviews',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Ratings are calculated based on feedback from completed jobs. Each review evaluates several key aspects of the service provided.',
                    style: TextStyle(fontSize: 15, height: 1.5, color: Colors.black87),
                  ),
                  const SizedBox(height: 16),
                  _buildNoteItem(Icons.verified_user, 'Quality', 'Standard of work performed and attention to detail.'),
                  _buildNoteItem(Icons.speed, 'Speed', 'Timeliness and efficiency in completing the task.'),
                  _buildNoteItem(Icons.chat_bubble, 'Communication', 'Clarity, responsiveness, and professional dialogue.'),
                  _buildNoteItem(Icons.star, 'Professionalism', 'Overall conduct, reliability, and attitude.'),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: const Text('Got it', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNoteItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(description, style: TextStyle(fontSize: 13, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.userName}\'s Reviews'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _reviewsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.green));
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
          }

          final reviews = snapshot.data ?? [];
          if (reviews.isEmpty) {
            return const Center(
              child: Text(
                'No reviews yet.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final averages = _calculateAverages(reviews);
          final overallAvg = _calculateOverallAverage(averages);

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _buildBreakdownSection(averages, overallAvg, reviews.length),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Text(
                    'Review History',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return _buildReviewItem(reviews[index]);
                  },
                  childCount: reviews.length,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBreakdownSection(Map<String, double> averages, double overallAvg, int count) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                overallAvg.toStringAsFixed(1),
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < overallAvg.round() ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 28,
                      );
                    }),
                  ),
                  InkWell(
                    onTap: _showRatingNotes,
                    child: Text(
                      'Based on $count review${count == 1 ? '' : "s"}',
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontSize: 14,
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('Category Breakdown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              children: averages.entries.map((entry) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(entry.key, style: const TextStyle(fontSize: 14)),
                    ),
                    Expanded(
                      flex: 4,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: entry.value / 5.0,
                          backgroundColor: Colors.grey.shade200,
                          color: Colors.amber,
                          minHeight: 8,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      entry.value.toStringAsFixed(1),
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
              )).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(Map<String, dynamic> review) {
    final jobCategory = review['jobCategory'] as String? ?? 'General Task';
    double avgRating = (review['averageRating'] as num?)?.toDouble() ?? 0.0;
    final ratings = review['ratings'] as Map<String, dynamic>? ?? {};
    
    if (avgRating == 0.0 && ratings.isNotEmpty) {
      double sum = 0;
      for (var val in ratings.values) {
        sum += (val as num).toDouble();
      }
      avgRating = sum / ratings.length;
    }

    final additionalInfo = review['additionalInfo'] as String? ?? '';
    final createdAt = review['createdAt'] as Timestamp?;
    final dateStr = createdAt != null ? DateFormat('MMM d, yyyy').format(createdAt.toDate()) : 'Unknown date';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        childrenPadding: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                jobCategory,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 20),
                const SizedBox(width: 4),
                Text(
                  avgRating.toStringAsFixed(1),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ],
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            dateStr,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
          ),
        ),
        children: [
          if (additionalInfo.isNotEmpty) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '"$additionalInfo"',
                style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.black87, height: 1.4),
              ),
            ),
            const SizedBox(height: 16),
          ],
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Rating Breakdown',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          const SizedBox(height: 8),
          ...ratings.entries.map((entry) {
            final double value = (entry.value as num).toDouble();
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(entry.key, style: TextStyle(fontSize: 13, color: Colors.grey.shade700)),
                  ),
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < value.round() ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 16,
                      );
                    }),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    value.toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
