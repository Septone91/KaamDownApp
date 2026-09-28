import 'package:app/providers/language_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LanguageProvider', () {
    test('starts with English when no language has been saved', () async {
      SharedPreferences.setMockInitialValues({});

      final provider = LanguageProvider();
      await Future<void>.delayed(Duration.zero);

      expect(provider.currentLocale.languageCode, 'en');
    });

    test('loads a saved language and persists later changes', () async {
      SharedPreferences.setMockInitialValues({'language_code': 'bn'});

      final provider = LanguageProvider();
      await Future<void>.delayed(Duration.zero);

      expect(provider.currentLocale.languageCode, 'bn');

      await provider.changeLanguage('es');

      expect(provider.currentLocale.languageCode, 'es');
      expect(
        (await SharedPreferences.getInstance()).getString('language_code'),
        'es',
      );
    });

    test('notifies listeners when the selected language changes', () async {
      SharedPreferences.setMockInitialValues({});
      final provider = LanguageProvider();
      await Future<void>.delayed(Duration.zero);
      var notifications = 0;
      provider.addListener(() => notifications++);

      await provider.changeLanguage('bn');

      expect(notifications, 1);
      provider.dispose();
    });
  });
}
