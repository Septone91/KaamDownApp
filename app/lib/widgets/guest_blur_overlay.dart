import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app/providers/auth_provider.dart';
import 'package:app/screens/landing_screen.dart';

class GuestBlurOverlay extends StatelessWidget {
  final Widget child;
  final bool isGuest;

  const GuestBlurOverlay({
    super.key,
    required this.child,
    required this.isGuest,
  });

  void _promptSignup(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign up Required', textAlign: TextAlign.center),
        content: const Text(
          'Create an account or log in to view full details and interact with this post.',
          textAlign: TextAlign.center,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LandingScreen()),
                (route) => false,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sign Up / Log In'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isGuest) return child;

    return GestureDetector(
      onTap: () => _promptSignup(context),
      child: Stack(
        children: [
          ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: child,
          ),
          Positioned.fill(
            child: Container(
              color: Colors.white.withOpacity(0.1),
              child: const Center(
                child: Icon(Icons.lock_outline, size: 40, color: Colors.black54),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
