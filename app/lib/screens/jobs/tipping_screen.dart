import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:app/core/theme.dart';
import 'package:app/screens/dashboard_screen.dart';

class TippingScreen extends StatefulWidget {
  const TippingScreen({super.key});

  @override
  State<TippingScreen> createState() => _TippingScreenState();
}

class _TippingScreenState extends State<TippingScreen> {
  late ConfettiController _confettiController;
  double _currentTipIndex = 2.0; // Defaults to index 2 ($5)
  bool _isProcessing = false;

  final List<int> _tipTiers = [1, 3, 5, 10, 20];
  final List<String> _tipDescriptions = [
    "A pat on the back.",
    "Buy the dev a Chai.",
    "Buy the dev a Coffee.",
    "Keep the servers running for a day.",
    "You are an absolute legend.",
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _processTip() async {
    setState(() {
      _isProcessing = true;
    });

    // TODO: Implement actual RevenueCat purchase flow here.
    // Example:
    // final productId = 'tip_tier_${_tipTiers[_currentTipIndex.toInt()]}';
    // await Purchases.purchaseProduct(productId);
    
    await Future.delayed(const Duration(milliseconds: 1500)); // Simulate network request

    if (!mounted) return;

    setState(() {
      _isProcessing = false;
    });

    _confettiController.play();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Thank You! ❤️', textAlign: TextAlign.center),
          content: Text(
            'Your generous tip of \$${_tipTiers[_currentTipIndex.toInt()]} helps keep Kaam Down free for everyone. We appreciate you!',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 14.0),
              ),
              onPressed: () {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const DashboardScreen()),
                  (route) => false,
                );
              },
              child: const Text('Return Home', style: TextStyle(fontSize: 16)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final tipAmount = _tipTiers[_currentTipIndex.toInt()];
    final tipDescription = _tipDescriptions[_currentTipIndex.toInt()];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const DashboardScreen()),
            (route) => false,
          ),
        ),
      ),
      body: Stack(
        children: [
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  const Text(
                    'Keep Kaam Down Free & Ad-Free.',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimaryColor,
                      height: 1.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Kaam Down is built to support our community without taking a cut from Helpers. If you love the app, a small tip helps cover server costs and keeps the platform growing.',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textSecondaryColor,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  // Dynamic Text Anchor
                  Text(
                    tipDescription,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.secondaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Slider Output
                  Text(
                    'Tip \$${tipAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.textPrimaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  // Discrete Slider
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppTheme.primaryColor,
                      inactiveTrackColor: AppTheme.primaryColor.withValues(alpha: 0.2),
                      thumbColor: AppTheme.primaryColor,
                      overlayColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                      valueIndicatorColor: AppTheme.primaryColor,
                      trackHeight: 8.0,
                    ),
                    child: Slider(
                      value: _currentTipIndex,
                      min: 0,
                      max: 4,
                      divisions: 4,
                      onChanged: (value) {
                        setState(() {
                          _currentTipIndex = value;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('\$1', style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold)),
                      Text('\$20', style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const Spacer(flex: 2),
                  ElevatedButton(
                    onPressed: _isProcessing ? null : _processTip,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryColor,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : const Text(
                            'Support Kaam Down',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _isProcessing
                        ? null
                        : () => Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(builder: (_) => const DashboardScreen()),
                              (route) => false,
                            ),
                    child: const Text(
                      'No Thanks',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppTheme.textSecondaryColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Confetti overlay
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.05,
              numberOfParticles: 50,
              maxBlastForce: 100,
              minBlastForce: 80,
              gravity: 0.2,
              colors: const [
                AppTheme.primaryColor,
                AppTheme.secondaryColor,
                Colors.yellow,
                Colors.blue,
                Colors.pink,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
