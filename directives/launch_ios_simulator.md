# Directive: Launch iOS Simulator & Run App (Xcode 27+)

## Goal
Boot iOS simulator devices and run the Flutter application on macOS with Xcode 27+, where `Simulator.app` has been replaced by `DeviceHub.app`.

## Execution Script
- `execution/launch_ios_simulator.py`

## Commands
1. **List available simulators**:
   ```bash
   python3 execution/launch_ios_simulator.py list
   ```
2. **Boot simulator and open DeviceHub GUI**:
   ```bash
   python3 execution/launch_ios_simulator.py boot [--device "iPhone 17 Pro"]
   ```
3. **Boot simulator, open DeviceHub GUI, and launch Flutter app**:
   ```bash
   python3 execution/launch_ios_simulator.py run --project-dir ./app [--device "iPhone 17 Pro"]
   ```
