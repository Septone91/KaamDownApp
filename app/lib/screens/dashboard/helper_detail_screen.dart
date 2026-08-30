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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          color: Theme.of(context).primaryColor,
          fontWeight: FontWeight.bold,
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
    
    final averageRating = (helperData['averageRating'] as num?)?.toDouble() ?? 0.0;
    final reviewCount = (helperData['reviewCount'] as num?)?.toInt() ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Helper Profile'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.grey.shade200,
                  child: Icon(Icons.person, size: 40, color: Colors.grey.shade500),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 16, color: Colors.grey.shade600),
                          const SizedBox(width: 4),
                          Text(
                            location,
                            style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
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
                                const Icon(Icons.star, size: 16, color: Colors.amber),
                                const SizedBox(width: 4),
                                Text(
                                  reviewCount > 0 
                                      ? '${averageRating.toStringAsFixed(1)} ($reviewCount)' 
                                      : 'New',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey.shade700,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(Icons.attach_money, size: 16, color: Colors.green.shade600),
                          const SizedBox(width: 4),
                          Text(
                            rate,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.green.shade700),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            const Text('Bio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(
              bio,
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
            const SizedBox(height: 32),
            const Text('Skills', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: skills.map((s) => _buildMiniTag(context, s)).toList(),
            ),
            if (portfolioUrls.isNotEmpty) ...[
              const SizedBox(height: 32),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Portfolio', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Spacer(),
                  Text('${portfolioUrls.length}/6', style: const TextStyle(color: Colors.grey)),
                ],
              ),
              const SizedBox(height: 12),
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
            const SizedBox(height: 48),
            if (Provider.of<AuthProvider>(context).user?.uid != helperId)
              ElevatedButton(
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
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text('Hire Helper', style: TextStyle(fontSize: 16)),
              ),
          ],
        ),
      ),
    );
  }
}
