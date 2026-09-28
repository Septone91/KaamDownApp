import 'package:app/services/tour_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await TourService.init();
  });

  group('TourService', () {
    test('tour state is isolated by user', () async {
      expect(await TourService.hasSeenHelperMarketTour('user-1'), isFalse);
      expect(await TourService.hasSeenHelperMarketTour('user-2'), isFalse);

      await TourService.markHelperMarketTourSeen('user-1');

      expect(await TourService.hasSeenHelperMarketTour('user-1'), isTrue);
      expect(await TourService.hasSeenHelperMarketTour('user-2'), isFalse);
    });

    test('different roles and tabs keep independent seen states', () async {
      await TourService.markHelperProjectsTourSeen('user-1');

      expect(await TourService.hasSeenHelperProjectsTour('user-1'), isTrue);
      expect(await TourService.hasSeenHelperMarketTour('user-1'), isFalse);
      expect(await TourService.hasSeenHostProjectsTour('user-1'), isFalse);
    });

    test(
      'sync state is false before a tour is seen and true after marking',
      () async {
        expect(TourService.hasSeenHostProfileTourSync('user-1'), isFalse);

        await TourService.markHostProfileTourSeen('user-1');

        expect(TourService.hasSeenHostProfileTourSync('user-1'), isTrue);
      },
    );
  });
}
