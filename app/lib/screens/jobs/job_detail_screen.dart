import 'package:flutter/material.dart';

class JobDetailScreen extends StatefulWidget {
  final bool isClient;
  // State A = true (Open), State B = false (In Progress)
  final bool isStateA;

  const JobDetailScreen({
    super.key,
    required this.isClient,
    this.isStateA = true,
  });

  @override
  State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  late bool _currentStateA;

  @override
  void initState() {
    super.initState();
    _currentStateA = widget.isStateA;
  }

  void _acceptCandidate() {
    setState(() {
      _currentStateA = false;
    });
  }

  void _applyForJob() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Submit Your Bid',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Price (\$)',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Cover Letter / Description',
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('Bid submitted!')));
              },
              child: const Text('Send Bid'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status Header
            Container(
              color: _currentStateA
                  ? Colors.blue.shade50
                  : Colors.green.shade50,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  _currentStateA ? 'STATUS: OPEN' : 'STATUS: IN PROGRESS',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _currentStateA
                        ? Colors.blue.shade700
                        : Colors.green.shade700,
                  ),
                ),
              ),
            ),

            // Job Summary
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Yard Work',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '\$50 - \$100 (Fixed)',
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Need someone to mow the front and back yard and trim the hedges. Equipment provided.',
                      style: TextStyle(height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Austin, TX',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Contractor UI vs Client UI
            if (!widget.isClient)
              _buildContractorView()
            else
              _buildClientView(),
          ],
        ),
      ),
    );
  }

  Widget _buildContractorView() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: _currentStateA
          ? ElevatedButton(
              onPressed: _applyForJob,
              child: const Text('Apply for Job'),
            )
          : Column(
              children: [
                const Icon(Icons.handshake, size: 48, color: Colors.green),
                const SizedBox(height: 16),
                const Text(
                  'You got the job!',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.facebook),
                  label: const Text('Contact Host (Facebook)'),
                ),
              ],
            ),
    );
  }

  Widget _buildClientView() {
    if (_currentStateA) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Candidate Applications',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            const SizedBox(height: 32),
            Center(
              child: Text(
                'No candidates have applied yet.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
            ),
          ],
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const Icon(Icons.handshake, size: 48, color: Colors.blue),
            const SizedBox(height: 16),
            const Text(
              'Helper Hired: John Doe',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.facebook),
                label: const Text('Contact Helper (Facebook)'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1877F2), // Facebook Blue
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () {
                // Navigate to review screen
              },
              child: const Text('Mark as Complete & Review'),
            ),
          ],
        ),
      );
    }
  }
}
