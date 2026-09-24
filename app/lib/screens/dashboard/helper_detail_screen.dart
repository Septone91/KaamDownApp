import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/screens/jobs/create_job_post_screen.dart';
import 'package:app/screens/dashboard/user_reviews_screen.dart';

class HelperDetailScreen extends StatelessWidget {
  final String helperId;
  final Map<String, dynamic> helperData;

  const HelperDetailScreen({
    super.key,
    required this.helperId,
    required this.helperData,
  });

  Widget _buildMiniTag(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey.shade700,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = helperData['name'] ?? 'Unknown Helper';
    final city = helperData['city'] ?? '';
    final state = helperData['state'] ?? '';
    final location = '$city, $state'.trim();
    final bio = helperData['bio'] ?? 'No bio provided.';
    final rate = helperData['hourlyRate'] != null ? '\$${helperData['hourlyRate']}/hr' : 'Rate not set';
    final skills = List<String>.from(helperData['skills'] ?? []);
    final List<String> portfolioUrls = helperData['portfolioUrls'] != null ? List<String>.from(helperData['portfolioUrls']) : [];
    
    final averageRating = (helperData['averageRating'] as num?)?.toDouble() ?? (helperData['contractorRating'] as num?)?.toDouble() ?? 0.0;
    final reviewCount = (helperData['reviewCount'] as num?)?.toInt() ?? (helperData['contractorReviewCount'] as num?)?.toInt() ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text('Helper Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFFFAFAFA),
        foregroundColor: Colors.black87,
      ),
      bottomNavigationBar: Provider.of<AuthProvider>(context).user?.uid != helperId
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CreateJobPostScreen(
                          privateContractorId: helperId,
                          privateContractorName: name,
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF889B77),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(56),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text('Hire Helper', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            )
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: const Color(0xFFF0F4EC),
                    child: Icon(Icons.person, size: 40, color: const Color(0xFF98A3B6)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.location_on_outlined, size: 16, color: Colors.grey.shade600),
                            const SizedBox(width: 4),
                            Text(
                              location,
                              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => UserReviewsScreen(
                                      userId: helperId,
                                      userName: name,
                                      isForHost: false,
                                    ),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  const Icon(Icons.star_outline, size: 16, color: Colors.amber),
                                  const SizedBox(width: 4),
                                  Text(
                                    reviewCount > 0 
                                        ? '${averageRating.toStringAsFixed(1)} ($reviewCount)' 
                                        : 'New',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2C3E50),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Icon(Icons.attach_money, size: 16, color: const Color(0xFF6F8B60)),
                            const SizedBox(width: 2),
                            Text(
                              rate,
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Bio Section
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF4F6F0),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Bio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF2C3E50))),
                  const SizedBox(height: 12),
                  Text(
                    bio,
                    style: TextStyle(fontSize: 15, height: 1.5, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Skills Section
            const Text('Skills', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF2C3E50))),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: skills.map((s) => _buildMiniTag(context, s)).toList(),
            ),
            
            // Portfolio Section
            if (portfolioUrls.isNotEmpty) ...[
              const SizedBox(height: 32),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Portfolio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF2C3E50))),
                  const Spacer(),
                  Text('${portfolioUrls.length}/6', style: const TextStyle(color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: portfolioUrls.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (context, index) {
                  return Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: FileImage(File(portfolioUrls[index])),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
