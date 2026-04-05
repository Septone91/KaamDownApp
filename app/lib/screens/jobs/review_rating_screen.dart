import 'package:flutter/material.dart';

class ReviewRatingScreen extends StatefulWidget {
  final bool isClient; // Determines if rating Host or Helper

  const ReviewRatingScreen({super.key, required this.isClient});

  @override
  State<ReviewRatingScreen> createState() => _ReviewRatingScreenState();
}

class _ReviewRatingScreenState extends State<ReviewRatingScreen> {
  int _starRating = 0;
  final TextEditingController _feedbackController = TextEditingController();
  final TextEditingController _tipController = TextEditingController(
    text: '10',
  );

  // Toggles
  bool _onTime = false;
  bool _greatCommunication = false;
  bool _highQuality = false;

  @override
  void dispose() {
    _feedbackController.dispose();
    _tipController.dispose();
    super.dispose();
  }

  Widget _buildStar(int index) {
    return IconButton(
      icon: Icon(
        index <= _starRating ? Icons.star : Icons.star_border,
        color: Theme.of(context).primaryColor,
        size: 40,
      ),
      onPressed: () {
        setState(() {
          _starRating = index;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final String targetLabel = widget.isClient ? 'Helper' : 'Host';

    return Scaffold(
      appBar: AppBar(title: Text('Rate your \$targetLabel')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'How was your experience with the \$targetLabel?',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),

              // Overall Star Rating Component
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) => _buildStar(index + 1)),
              ),
              const SizedBox(height: 32),

              // Criteria Toggles
              const Text(
                'What stood out?',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                children: [
                  FilterChip(
                    label: const Text('On Time'),
                    selected: _onTime,
                    onSelected: (val) => setState(() => _onTime = val),
                  ),
                  FilterChip(
                    label: const Text('Great Communication'),
                    selected: _greatCommunication,
                    onSelected: (val) =>
                        setState(() => _greatCommunication = val),
                  ),
                  FilterChip(
                    label: const Text('High Quality'),
                    selected: _highQuality,
                    onSelected: (val) => setState(() => _highQuality = val),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Feedback Text Box
              const Text(
                'Add Notes (Optional)',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _feedbackController,
                maxLength: 500,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Share more about your experience...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 40),

              // Tip/Donate Module
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context).primaryColor.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.favorite, color: Colors.pink, size: 32),
                    const SizedBox(height: 12),
                    const Text(
                      'KAAM’d Down? Let us know how our app helped you today! Please feel free to tip the app to keep this community service running!',
                      textAlign: TextAlign.center,
                      style: TextStyle(height: 1.4, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        const Text(
                          'Donate amount: \$',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextFormField(
                            controller: _tipController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                            ),
                            validator: (val) {
                              if (val == null || val.isEmpty) return null;
                              final amt = int.tryParse(val);
                              if (amt == null || amt < 0 || amt > 50)
                                return 'Must be \$0-\$50';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '* Tipping is optional and does not affect your profile.',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // Submit
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Review Submitted!')),
                  );
                },
                child: const Text('Submit Review'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
