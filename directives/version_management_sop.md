# SOP: App Version Management & In-App Updates

This document outlines the standard operating procedure for managing releases, version numbers, and the in-app update mechanisms for Kaam Down.

## 1. Versioning Standard
We use Semantic Versioning: `MAJOR.MINOR.PATCH+BUILD`
- `MAJOR`: Breaking changes, complete UI overhauls, or significant core pivots.
- `MINOR`: New features or significant improvements (backwards-compatible).
- `PATCH`: Bug fixes and minor tweaks.
- `BUILD`: Increment this on *every* new app bundle sent to the App Store / Play Store, even if the version hasn't changed.

## 2. Managing Versions via Script
All version management must use the deterministic Python script in `execution/manage_version.py`. Do not manually edit `pubspec.yaml` or `VERSION_HISTORY.md` unless strictly necessary.

**Commands:**
- View status: `python3 execution/manage_version.py --status`
- Bump version: `python3 execution/manage_version.py --bump patch` (or `minor`, `major`)
- Add notes: `python3 execution/manage_version.py --notes "Added chat functionality"`
- Update Minimum Supported Version: `python3 execution/manage_version.py --min-version "1.1.0"`

## 3. Remote Config / Firestore Schema
The app reads its update requirements from Firestore (`app_config/version`). This document must be **Publicly Readable** but **Admin-Write Only**.

### Schema:
```json
{
  "latest_version": "1.0.0",
  "min_supported_version": "1.0.0",
  "build_number": 1,
  "ios_store_url": "https://apps.apple.com/app/...",
  "android_store_url": "https://play.google.com/store/apps/details?id=com.example.app",
  "release_notes": "Bug fixes and improvements",
  "updated_at": "Timestamp"
}
```

### Soft vs. Force Updates:
- **Soft Update:** If the user's version is less than `latest_version` but greater than or equal to `min_supported_version`, they see a dismissible prompt.
- **Force Update:** If the user's version is strictly less than `min_supported_version`, the app presents a blocking screen. Only bump `min_supported_version` when older apps will physically crash or cause data corruption (e.g., API changes, discontinued endpoints).

## 4. Release Process
1. Test and finalize the build.
2. Run `python3 execution/manage_version.py --bump patch --notes "Brief description of changes"`.
3. If this release breaks older versions, run `python3 execution/manage_version.py --min-version "1.x.x"`.
4. Run `python3 execution/manage_version.py --print-config` to verify the Firestore payload.
5. Either run `python3 execution/manage_version.py --push-firestore` (if credentials are set up) OR manually copy the printed JSON payload to the Firebase Console `app_config/version` document.
6. Build and deploy the app to Apple App Store & Google Play Store.
