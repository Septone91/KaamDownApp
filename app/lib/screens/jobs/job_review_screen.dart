import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:app/screens/jobs/tipping_screen.dart';

class JobReviewScreen extends StatefulWidget {
  final String jobId;
  final Map<String, dynamic> jobData;
  final bool isClient;

  const JobReviewScreen({
    super.key,
    required this.jobId,
    required this.jobData,
    required this.isClient,
  });

  @override
  State<JobReviewScreen> createState() => _JobReviewScreenState();
}

class _JobReviewScreenState extends State<JobReviewScreen> {
  final _additionalInfoController = TextEditingController();
  final Map<String, double> _ratings = {};
  bool _isSubmitting = false;

  late final List<_RatingCategory> _categories;

  @override
  void initState() {
    super.initState();
    _categories = _getRatingCategories();
    for (var cat in _categories) {
      _ratings[cat.title] = 0.0;
    }
  }

  List<_RatingCategory> _getRatingCategories() {
    if (!widget.isClient) {
      return [
        _RatingCategory('Job Accuracy & Scope', 'Did the Host accurately describe the size and condition of the job before the work began?'),
        _RatingCategory('Communication', 'Was the Host responsive to questions during the bidding process or while the Helper was en route?'),
        _RatingCategory('Environment & Safety', 'Was the household environment safe and free of hazards?'),
        _RatingCategory('Payment & Professionalism', 'Once the job was completed, did the Host promptly pay for the work done?'),
        _RatingCategory('Respectful Treatment', 'Was the Host polite, respectful, and professional throughout the interaction?'),
      ];
    }

    final category = widget.jobData['category'] ?? '';
    if (category.contains('Kitchen')) {
      return [
        _RatingCategory('Order Accuracy', 'Did they get the exact items requested and pick high-quality produce?'),
        _RatingCategory('Food Safety & Hygiene', 'Did they maintain a clean workspace and avoid cross-contamination?'),
        _RatingCategory('Quality & Taste', 'Was the food prepared well and adhered to dietary needs?'),
        _RatingCategory('Attention to Detail', 'Were ingredients chopped and stored to specifications?'),
      ];
    } else if (category.contains('Cleaning')) {
      return [
        _RatingCategory('Thoroughness', 'Did they clean hard-to-reach areas instead of just surface-level?'),
        _RatingCategory('Care of Property', 'Did they handle fragile items carefully with correct supplies?'),
        _RatingCategory('Post-Job Condition', 'Does the home smell fresh without residue left behind?'),
      ];
    } else if (category.contains('Gardening') || category.contains('Lawn')) {
      return [
        _RatingCategory('Physical Effort & Execution', 'Did they effectively clear brush, mow evenly, or rake?'),
        _RatingCategory('Care & Knowledge', 'Did they prune bushes correctly without damaging plants?'),
        _RatingCategory('Cleanup & Disposal', 'Did they bag yard waste and haul away debris properly?'),
      ];
    } else {
      return [
        _RatingCategory('Overall Quality', 'How would you rate the overall quality of the service?'),
        _RatingCategory('Timeliness', 'Was the task finished within the expected timeframe?'),
        _RatingCategory('Professionalism', 'Did they conduct themselves professionally?'),
      ];
    }
  }

  Future<void> _submitReview() async {
    // Validate if at least some rating was given (or enforce all)
    bool hasUnrated = _ratings.values.any((r) => r == 0.0);
    if (hasUnrated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a rating for all categories')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final db = FirebaseFirestore.instanceFor(app: Firebase.app(), databaseId: '(default)');
      final reviewerId = widget.isClient ? widget.jobData['clientId'] : widget.jobData['assignedContractorId'];
      final revieweeId = widget.isClient ? widget.jobData['assignedContractorId'] : widget.jobData['clientId'];
      final jobCategory = widget.jobData['category'] ?? 'General Task';
      final reviewAvg = _ratings.values.reduce((a, b) => a + b) / _ratings.length;

      // Save the review details in 'reviews' collection
      await db.collection('reviews').add({
        'jobId': widget.jobId,
        'jobCategory': jobCategory,
        'reviewerId': reviewerId,
        'revieweeId': revieweeId,
        'isClientReviewingContractor': widget.isClient,
        'ratings': _ratings,
        'averageRating': reviewAvg,
        'additionalInfo': _additionalInfoController.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Update Job status
      final jobRef = db.collection('jobs').doc(widget.jobId);
      final updateData = <String, dynamic>{
        widget.isClient ? 'clientReviewStatus' : 'contractorReviewStatus': 'completed',
      };

      // We should read the job inside a transaction to prevent race conditions on making it 'complete'
      await db.runTransaction((transaction) async {
        // 1. PERFORM ALL READS
        final jobDoc = await transaction.get(jobRef);
        final userRef = db.collection('users').doc(revieweeId);
        final userDoc = await transaction.get(userRef);
        
        final availableRef = db.collection('available_contractors').doc(revieweeId);
        final availableDoc = await transaction.get(availableRef);

        if (!jobDoc.exists) return;

        // 2. PERFORM ALL CALCULATIONS
        final currentData = jobDoc.data()!;
        final otherReviewStatusField = widget.isClient ? 'contractorReviewStatus' : 'clientReviewStatus';
        final isOtherCompleted = currentData[otherReviewStatusField] == 'completed';

        if (isOtherCompleted) {
          updateData['status'] = 'completed';
          updateData['isReviewed'] = true;
        }
        
        transaction.update(jobRef, updateData);

        // Check pairwise throttling
        final reviewerReviews = await db.collection('reviews')
            .where('reviewerId', isEqualTo: reviewerId)
            .where('revieweeId', isEqualTo: revieweeId)
            .get();

        bool isCollusion = reviewerReviews.size > 2;

        if (isCollusion) {
          if (userDoc.exists) {
            transaction.update(userRef, {
              'flaggedForCollusion': true,
            });
          }
        }

        final reviewCountField = widget.isClient ? 'contractorReviewCount' : 'clientReviewCount';
        final averageRatingField = widget.isClient ? 'contractorRating' : 'clientRating';

        final allReviews = await db.collection('reviews')
            .where('revieweeId', isEqualTo: revieweeId)
            .where('isClientReviewingContractor', isEqualTo: widget.isClient)
            .get();

        int newCount = allReviews.size;
        double totalScore = 0.0;
        for (var doc in allReviews.docs) {
          totalScore += (doc.data()['averageRating'] as num?)?.toDouble() ?? 0.0;
        }
        double newAvg = newCount > 0 ? totalScore / newCount : 0.0;

        if (userDoc.exists) {
          transaction.update(userRef, {
            reviewCountField: newCount,
            averageRatingField: newAvg,
          });
        }
        
        if (availableDoc.exists && widget.isClient) {
          transaction.update(availableRef, {
            reviewCountField: newCount,
            averageRatingField: newAvg,
          });
        }
      });


      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const TippingScreen()),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  void dispose() {
    _additionalInfoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Job Review'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.isClient ? 'Rate Your Helper' : 'Rate Your Host',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Please provide honest feedback. This helps improve the quality of our community.',
              style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 32),
            ..._categories.map((cat) => Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cat.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(cat.description, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(5, (index) {
                      int starValue = index + 1;
                      bool isSelected = _ratings[cat.title]! >= starValue;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _ratings[cat.title] = starValue.toDouble();
                          });
                        },
                        child: Icon(
                          isSelected ? Icons.star : Icons.star_border,
                          color: isSelected ? Colors.amber : Colors.grey.shade400,
                          size: 40,
                        ),
                      );
                    }),
                  ),
                ],
              ),
            )),
            const Divider(),
            const SizedBox(height: 16),
            const Text('Additional Feedback', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: _additionalInfoController,
              maxLength: 500,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: 'Share any extra thoughts or comments...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submitReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: _isSubmitting 
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Submit Review', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingCategory {
  final String title;
  final String description;
  _RatingCategory(this.title, this.description);
}
