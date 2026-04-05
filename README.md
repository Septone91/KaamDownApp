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

### 1. Launch a Target Device
If you are developing for Android natively, wake up an Android emulator:
```bash
# Check available emulators
flutter emulators

# Wake a specific emulator natively (e.g. Pixel_9)
flutter emulators --launch Pixel_9
```

### 2. Execute the Build
Compile the application debug loop natively into the activated emulator:
```bash
flutter run
```

---

## Development Architecture Notes
* **Data Seeding:** You do not need to manually create the `job_categories` inside Firestore. The `CategoryProvider` architecture possesses a self-healing function that natively flushes `Kitchen Assistance` and `House Cleaning` arrays to the database forcefully upon booting if the cache maps correctly.
* **Directives:** Active architectural rules guiding database topologies and optimization routing reside clearly inside `../directives/firestore_architecture_sop.md`. Ensure these architectural guidelines are upheld when shifting schemas!
