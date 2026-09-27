# Kaam Down - Local Development Setup Guide

This document outlines the strict installation requirements and execution instructions to bootstrap the **Kaam Down** application onto a brand-new development machine cleanly.

---

## 1. Prerequisites Software
Ensure the following core components are installed globally on your machine:
* **Flutter SDK**: [Download & Install Flutter](https://docs.flutter.dev/get-started/install/windows/desktop)
* **Android Studio**: Requires the Android SDK and Command-line Tools installed for the virtual devices.
* **Firebase CLI**: Install the Google Firebase tools globally to connect backend cloud schemas: `npm install -g firebase-tools`

---

## 2. Environment Bootstrap

### Retrieve the Repository
Clone this repository locally. The Flutter application is safely enclosed entirely within the `/app` directory explicitly separated from outer-system directives.
```bash
git clone <your-repository-url>
cd Kaam-Down-Clean/app
```

### Install Dependencies
Hydrate the environment cleanly by retrieving all specified pub.dev plugins:
```bash
flutter pub get
```

---

## 3. Firebase Configuration

Because the Firebase configuration files contain specific project hash keys, you will need to actively link the Flutter project to your distinct Firebase console project.

1. Authenticate your CLI terminal:
   ```bash
   firebase login
   ```
2. Activate the FlutterFire CLI globally:
   ```bash
   dart pub global activate flutterfire_cli
   ```
3. Run the configuration tool inside the `app/` directory and explicitly specify your distinct Firebase Project ID:
   ```bash
   flutterfire configure
   ```
   *(This will automatically produce your `lib/firebase_options.dart` securely)*

---

## 4. Booting the Application

### 2. Launch a Target Device

**For Android:**
```bash
# Check available emulators
flutter emulators

# Wake a specific emulator natively (e.g. Pixel_9)
flutter emulators --launch Pixel_9
```

**For iOS (macOS only):**
```bash
# Launch the iOS Simulator
open -a Simulator

# Alternatively, find available iOS devices
flutter devices
```

### 3. Execute the Build
Compile the application debug loop natively into the activated emulator/simulator:
```bash
flutter run
```

---

## 5. Core Features & Navigation

* **Deep Linking & QR Codes:** Kaam Down supports sharing profiles and jobs via deep links. Links generated open directly into the app on the respective detail screens. Users can also scan generated QR codes.
* **Localization & Filtering:** Fully localized in multiple languages (English, Hindi, Bengali, Urdu). The Market tab strictly filters job visibility based on the intersection of the Host's preferred languages and the Helper's fluent languages.
* **Onboarding Flow:** Smooth accordion-style skill selection limits active selection to one category at a time to keep the UI clean.

---

## Development Architecture Notes
* **Data Seeding:** You do not need to manually create the `job_categories` inside Firestore. The `CategoryProvider` architecture possesses a self-healing function that natively flushes `Kitchen Assistance` and `House Cleaning` arrays to the database forcefully upon booting if the cache maps correctly.
* **Directives:** Active architectural rules guiding database topologies and optimization routing reside clearly inside `../directives/firestore_architecture_sop.md`. Ensure these architectural guidelines are upheld when shifting schemas!
