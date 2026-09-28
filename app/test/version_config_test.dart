import 'package:app/services/version_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('VersionConfig.fromFirestore', () {
    test('uses safe defaults when fields are missing', () {
      final config = VersionConfig.fromFirestore({});

      expect(config.latestVersion, '1.0.0');
      expect(config.minSupportedVersion, '1.0.0');
      expect(config.iosStoreUrl, isEmpty);
      expect(config.androidStoreUrl, isEmpty);
      expect(config.releaseNotes, isEmpty);
    });

    test('preserves configured update metadata', () {
      final config = VersionConfig.fromFirestore({
        'latest_version': '2.4.1',
        'min_supported_version': '2.0.0',
        'ios_store_url': 'https://example.test/ios',
        'android_store_url': 'https://example.test/android',
        'release_notes': 'Bug fixes',
      });

      expect(config.latestVersion, '2.4.1');
      expect(config.minSupportedVersion, '2.0.0');
      expect(config.iosStoreUrl, 'https://example.test/ios');
      expect(config.androidStoreUrl, 'https://example.test/android');
      expect(config.releaseNotes, 'Bug fixes');
    });
  });
}
