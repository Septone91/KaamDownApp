---
name: ios-simulator-launcher
description: >-
  Manage, boot, and display iOS simulators and run Flutter/iOS apps on macOS with Xcode 27+
  where Simulator.app has been replaced by DeviceHub. Use when launching iOS simulators,
  running apps on iOS simulators, or troubleshooting 'Could not find Simulator app' / 'Unable to find any emulator sources'.
---

# iOS Simulator & DeviceHub Launcher

This skill guides AntiGravity agents in booting, displaying, and running apps on iOS Simulators on macOS with **Xcode 27+**.

## Background: Xcode 27 Architecture Change

In Xcode 27+, Apple removed the legacy standalone `Simulator.app` (`/Applications/Xcode.app/Contents/Developer/Applications/Simulator.app`) and replaced it with **Device Hub** (`/Applications/Xcode.app/Contents/Applications/DeviceHub.app`):
- `open -a Simulator` fails with `Unable to find application named 'Simulator'`.
- `flutter emulators` fails with `Unable to find any emulator sources`.
- Simulators are managed headlessly via `xcrun simctl` and their visual interface is displayed via **Device Hub**.

---

## Recommended Workflow: Automated Helper Script

Use the deterministic helper script located in `scripts/launch_ios_simulator.py`:

### 1. List Available iOS Simulators
```bash
python3 scripts/launch_ios_simulator.py list
```
Displays device state (Booted/Shutdown), device name, runtime version, and UDID.

### 2. Boot Simulator and Launch DeviceHub GUI
```bash
# Boot default / preferred device (iPhone Pro model) and open DeviceHub
python3 scripts/launch_ios_simulator.py boot

# Boot a specific simulator by name or UDID
python3 scripts/launch_ios_simulator.py boot --device "iPhone 17 Pro"
```
This boots the device using `xcrun simctl boot`, monitors boot completion via `xcrun simctl bootstatus`, and opens `DeviceHub.app` for the visual UI.

### 3. Run Flutter App Directly
```bash
# Boot simulator, open DeviceHub, and execute flutter run
python3 scripts/launch_ios_simulator.py run --project-dir ./app --device "iPhone 17 Pro"
```

---

## Manual Step-by-Step Procedure

If running commands directly without the script:

### Step 1: Check Available Devices
```bash
xcrun simctl list devices available
```

### Step 2: Boot Desired Simulator
```bash
xcrun simctl boot "<DEVICE_NAME_OR_UDID>"
# Wait until boot is complete:
xcrun simctl bootstatus "<DEVICE_NAME_OR_UDID>" -b
```

### Step 3: Open GUI in DeviceHub
```bash
open -a DeviceHub
```
Inside Device Hub, the booted simulator screen appears in the canvas. If needed, click **View Screen** or **Expand to view all controls**.

### Step 4: Verify in Flutter & Run
```bash
flutter devices
flutter run -d "<DEVICE_UDID>"
```

---

## Troubleshooting

1. **`defaults write com.apple.dt.DeviceKit hostKeybindingPolicy -int 0`**:
   Run this if keyboard shortcuts (like `⌘S` or hardware navigation) are intercepted or not working when focusing the simulator screen in Device Hub.

2. **CoreSimulator background service reset**:
   If devices hang during boot or simctl becomes unresponsive:
   ```bash
   sudo killall -9 com.apple.CoreSimulator.CoreSimulatorService
   ```

3. **Checking Runtimes**:
   To see all installed iOS simulator runtimes:
   ```bash
   xcrun simctl list runtimes
   ```
