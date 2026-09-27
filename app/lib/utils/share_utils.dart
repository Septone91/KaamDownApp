import 'package:share_plus/share_plus.dart';

class ShareUtils {
  /// Shares the provided URL using the native share sheet.
  static Future<void> shareUrl(String url, {String? subject}) async {
    await Share.share(url, subject: subject);
  }

  /// Generate a KaamDown job profile URL
  static String generateJobUrl(String jobId) {
    return 'https://kaamdown.app/job/$jobId';
  }

  /// Generate a KaamDown user profile URL
  static String generateUserUrl(String userId) {
    return 'https://kaamdown.app/user/$userId';
  }
}
