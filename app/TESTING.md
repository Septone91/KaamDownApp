# Testing strategy

## Verified baseline and commands

The Flutter package is `app/` and uses Flutter/Dart with Firebase Authentication, Cloud Firestore, and Cloud Functions. Cloud Functions are a separate Node.js 20 package in `functions/`. Firestore rules are in `app/firestore.rules`. There are no checked-in CI workflow files.

Run Flutter commands from `app/`:

```sh
flutter pub get
flutter test
flutter test --coverage
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter build apk --debug
```

The repository previously contained only Flutter's generated counter sample test. It did not represent app behavior; that test has been replaced by deterministic service, provider, configuration, and widget tests. Coverage is produced at `app/coverage/lcov.info` and is ignored by Git. LCOV includes only Dart libraries loaded by the test suite, so report the measured file scope alongside the percentage; it is not an app-wide denominator.

Verified baseline (Flutter 3.41.6, Dart 3.11.4): `flutter test --coverage` passes 17 tests and reports 121/194 executable lines (62.37%) across six libraries: `language_provider.dart` 13/13, `job_draft_service.dart` 42/42, `tour_service.dart` 25/56, `version_service.dart` 8/47, `share_utils.dart` 4/6, and `suspend_reason_dialog.dart` 29/30. The Functions `npm test` suite passes 5 tests. This measured Dart coverage is still not app-wide.

`flutter analyze` reports 196 existing diagnostics (0 errors, 53 warnings, 143 infos). The full format check identifies pre-existing files needing formatting; the newly added test files pass their targeted format check. `flutter build apk --debug` is blocked by the discontinued `uni_links` Android plugin lacking a namespace.

Run Functions dependency checks from `functions/`:

```sh
npm ci
npm audit --omit=dev
```

The Functions package uses Node's built-in test runner for pure domain logic (`npm test`). These tests do not exercise callable/trigger behavior or Firestore rules. Do not report Functions integration behavior or rules as tested until emulator-backed tests are added and run.

## Practical test pyramid

1. **Unit tests (fast, default):** Test pure transformations, serialization, validation, filtering, and state decisions in isolation. Include boundary and invalid-input cases. Prefer injected clocks, repositories, and clients over static Firebase singletons when extracting new logic.
2. **Backend/API integration:** Exercise callable/trigger behavior and Firestore rules against Firebase emulators with seeded fixtures and authenticated test identities. Keep production project IDs, credentials, and services out of local and CI tests. Cover authorization, ownership, suspended-user restrictions, report/review invariants, deletion/tombstone behavior, and rating aggregation.
3. **UI/widget tests:** Test observable navigation, validation/error/loading states, accessibility-relevant controls, and user-visible outcomes with fake providers/repositories. Avoid snapshots of implementation structure or tests that need Firebase initialization.
4. **End-to-end:** Reserve emulator-backed flows for a small number of high-value journeys: sign-in/onboarding and role selection; job creation, application, assignment/completion and review; reporting/moderation/suspension; sharing/deep links; and account deletion/restoration. Never run test flows against production.

## Determinism and data/security boundaries

- Use Flutter test bindings, fake repositories, in-memory preferences, fixed clocks, and local fixtures; do not use real credentials or production services.
- Firebase integration tests must point explicitly to Auth, Firestore, and Functions emulators. Fail clearly if an expected emulator is unavailable; never silently fall back to a cloud project.
- Assert permission outcomes and forbidden data changes as well as successful paths. Treat client-side checks as UX only; authorization must be verified against Firestore rules and callable-function enforcement.
- Avoid logging tokens, personal data, fixture secrets, or emulator credentials in test output.

## Coverage expectations and change guidance

Coverage is reported from the generated LCOV data, not inferred from test counts. No blanket percentage is set: the current suite is a small starting point, and business/UI architecture is still evolving. Add focused tests for changed behavior and high-risk boundaries; prioritize decision branches, failure handling, data ownership, and serialization contracts over exhaustive line coverage. Do not test private helpers or widget trees merely to raise a percentage.

As providers, repositories, and Firebase boundaries evolve, protect externally observable behavior and persisted/API contracts while keeping tests independent of unstable implementation details. For each change, add the smallest meaningful test at the lowest suitable layer, run that test and the relevant package checks, and report exact commands, outcomes, coverage data, and any emulator/tooling limitations. Never describe skipped or unavailable integration checks as passing.
