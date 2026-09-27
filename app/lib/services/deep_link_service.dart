import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uni_links/uni_links.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:app/screens/jobs/job_detail_screen.dart';
import 'package:app/screens/dashboard/helper_detail_screen.dart';
import 'package:app/screens/deleted_user_screen.dart';

class DeepLinkService {
  DeepLinkService._();
  static final DeepLinkService instance = DeepLinkService._();

  StreamSubscription? _sub;
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  void init() {
    // Check initial link if app was closed
    getInitialUri().then((uri) {
      if (uri != null) {
        _handleUri(uri);
      }
    });

    // Listen for incoming links while app is running
    _sub = uriLinkStream.listen((Uri? uri) {
      if (uri != null) {
        _handleUri(uri);
      }
    }, onError: (err) {
      debugPrint('Deep Link Error: $err');
    });
  }

  void dispose() {
    _sub?.cancel();
  }

  Future<void> _handleUri(Uri uri) async {
    if (uri.host == 'kaamdown.app') {
      final pathSegments = uri.pathSegments;
      if (pathSegments.isEmpty) return;

      // Wait a moment if the app just started to ensure navigator is ready
      await Future.delayed(const Duration(milliseconds: 500));
      
      final navigator = navigatorKey.currentState;
      if (navigator == null) return;

      if (pathSegments.first == 'job' && pathSegments.length > 1) {
        final jobId = pathSegments[1];
        navigator.push(
          MaterialPageRoute(
            builder: (context) => JobDetailScreen(jobId: jobId),
          ),
        );
      } else if (pathSegments.first == 'user' && pathSegments.length > 1) {
        final userId = pathSegments[1];
        // Fetch user data first since HelperDetailScreen requires it
        try {
          final doc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
          if (doc.exists) {
            navigator.push(
              MaterialPageRoute(
                builder: (context) => HelperDetailScreen(
                  helperId: userId,
                  helperData: doc.data() ?? {},
                ),
              ),
            );
          } else {
            navigator.push(
              MaterialPageRoute(
                builder: (context) => const DeletedUserScreen(),
              ),
            );
          }
        } catch (e) {
          debugPrint('Error fetching user for deep link: $e');
        }
      }
    }
  }
}
