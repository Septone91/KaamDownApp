import 'package:flutter_test/flutter_test.dart';
import 'package:app/services/job_draft_service.dart';
import 'package:app/utils/share_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DraftJob', () {
    test('round-trips all draft fields through JSON', () {
      final draft = DraftJob(
        title: 'Kitchen help',
        category: 'Kitchen Assistance',
        description: 'Prepare a meal',
        city: 'New York',
        state: 'NY',
        zip: '10001',
        timingWindow: 'Morning',
        budgetType: 'Fixed',
        budgetAmount: '100',
        photoUrls: ['photo.jpg'],
        subcategories: ['Food Cooking'],
        preferredLanguages: ['English'],
        preferredGender: 'Any',
      );

      final restored = DraftJob.fromJson(draft.toJson());

      expect(restored.toJson(), equals(draft.toJson()));
    });

    test('defaults optional lists when omitted from older draft data', () {
      final draft = DraftJob.fromJson({});

      expect(draft.photoUrls, isEmpty);
      expect(draft.subcategories, isEmpty);
      expect(draft.preferredLanguages, isEmpty);
    });
  });

  group('JobDraftService', () {
    late JobDraftService service;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      service = JobDraftService();
    });

    test('saves and loads a draft', () async {
      final draft = DraftJob(title: 'Kitchen help');

      await service.saveDraft(draft);

      expect((await service.loadDraft())?.title, 'Kitchen help');
    });

    test('clears a saved draft', () async {
      await service.saveDraft(DraftJob(title: 'Kitchen help'));

      await service.clearDraft();

      expect(await service.loadDraft(), isNull);
    });

    test('returns null for malformed saved JSON', () async {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString('job_draft', '{');

      expect(await service.loadDraft(), isNull);
    });
  });

  group('ShareUtils', () {
    test('builds job and user sharing URLs', () {
      expect(
        ShareUtils.generateJobUrl('job-123'),
        'https://kaamdown.app/job/job-123',
      );
      expect(
        ShareUtils.generateUserUrl('user-123'),
        'https://kaamdown.app/user/user-123',
      );
    });
  });
}
