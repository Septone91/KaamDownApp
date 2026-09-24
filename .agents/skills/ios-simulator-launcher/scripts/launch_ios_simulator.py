#!/usr/bin/env python3
"""
Helper script to boot and manage iOS simulators and launch Flutter/iOS apps.
Compatible with Xcode 27+ (DeviceHub) and earlier Xcode versions (Simulator.app).
"""

import argparse
import json
import os
import shutil
import subprocess
import sys
from typing import Dict, List, Optional, Tuple


def run_cmd(cmd: List[str], check: bool = True, capture_output: bool = True) -> subprocess.CompletedProcess:
    """Run a command with proper error handling."""
    try:
        return subprocess.run(
            cmd,
            check=check,
            capture_output=capture_output,
            text=True,
        )
    except subprocess.CalledProcessError as e:
        if capture_output:
            sys.stderr.write(f"Command failed: {' '.join(cmd)}\n")
            if e.stdout:
                sys.stderr.write(f"STDOUT: {e.stdout}\n")
            if e.stderr:
                sys.stderr.write(f"STDERR: {e.stderr}\n")
        raise


def get_available_devices() -> List[Dict]:
    """Fetch all available devices from simctl as a flattened list with runtime info."""
    proc = run_cmd(["xcrun", "simctl", "list", "devices", "available", "-j"])
    data = json.loads(proc.stdout)
    devices_by_runtime = data.get("devices", {})

    devices = []
    for runtime, device_list in devices_by_runtime.items():
        if "com.apple.CoreSimulator.SimRuntime.iOS" not in runtime:
            continue
        runtime_short = runtime.split(".")[-1]
        for dev in device_list:
            if dev.get("isAvailable", False):
                dev["runtime"] = runtime_short
                devices.append(dev)

    return devices


def find_target_device(device_query: Optional[str] = None) -> Tuple[Dict, bool]:
    """
    Find a target device matching the query (name or UDID).
    Returns (device_dict, was_already_booted).
    """
    devices = get_available_devices()
    if not devices:
        sys.stderr.write("No available iOS simulator devices found.\n")
        sys.exit(1)

    # 1. If explicit query provided: match by exact UDID or case-insensitive substring
    if device_query:
        query_lower = device_query.lower()
        # Exact UDID match first
        for dev in devices:
            if dev["udid"].lower() == query_lower:
                return dev, dev["state"] == "Booted"

        # Substring match on name
        for dev in devices:
            if query_lower in dev["name"].lower():
                return dev, dev["state"] == "Booted"

        sys.stderr.write(f"Device matching '{device_query}' not found among available simulators.\n")
        sys.exit(1)

    # 2. No query: if an iOS simulator is already Booted, use it
    booted_devices = [d for d in devices if d["state"] == "Booted"]
    if booted_devices:
        iphones = [d for d in booted_devices if "iphone" in d["name"].lower()]
        selected = iphones[0] if iphones else booted_devices[0]
        return selected, True

    # 3. Otherwise, select the latest/best iPhone (prefer iPhone Pro models)
    iphones = [d for d in devices if "iphone" in d["name"].lower()]
    if iphones:
        def score(d):
            s = 0
            if "pro" in d["name"].lower():
                s += 10
            return s

        iphones.sort(key=score, reverse=True)
        return iphones[0], False

    return devices[0], False


def open_gui() -> bool:
    """Launch the simulator GUI (DeviceHub in Xcode 27+, or Simulator in older Xcode)."""
    device_hub_path = "/Applications/Xcode.app/Contents/Applications/DeviceHub.app"
    if os.path.exists(device_hub_path):
        subprocess.run(["open", "-a", "DeviceHub"], check=False)
        return True

    try:
        res = subprocess.run(["open", "-a", "Simulator"], capture_output=True, check=False)
        return res.returncode == 0
    except Exception:
        return False


def boot_device(device: Dict, wait: bool = True) -> None:
    """Boot the given device UDID if not already booted."""
    udid = device["udid"]
    name = device["name"]

    if device.get("state") != "Booted":
        print(f"Booting {name} ({udid})...")
        run_cmd(["xcrun", "simctl", "boot", udid])

    if wait:
        print("Waiting for simulator to finish booting...")
        run_cmd(["xcrun", "simctl", "bootstatus", udid, "-b"])
        print(f"Simulator {name} is ready.")


def find_flutter_bin() -> Optional[str]:
    """Find the flutter binary in PATH or typical user installation directories."""
    which_flutter = shutil.which("flutter")
    if which_flutter:
        return which_flutter

    candidates = [
        os.path.expanduser("~/development/flutter/bin/flutter"),
        os.path.expanduser("~/flutter/bin/flutter"),
        "/opt/homebrew/bin/flutter",
        "/usr/local/bin/flutter",
    ]
    for p in candidates:
        if os.path.isfile(p) and os.access(p, os.X_OK):
            return p
    return None


def run_app_on_device(project_dir: str, udid: str, extra_flutter_args: List[str]) -> None:
    """Run `flutter run -d <udid>` in the specified project directory."""
    flutter_bin = find_flutter_bin()
    if not flutter_bin:
        sys.stderr.write("Flutter binary not found in PATH or standard directories.\n")
        sys.exit(1)

    cmd = [flutter_bin, "run", "-d", udid] + extra_flutter_args
    print(f"Executing: {' '.join(cmd)} in {project_dir}")
    subprocess.run(cmd, cwd=project_dir)


def main():
    parser = argparse.ArgumentParser(description="iOS Simulator & DeviceHub Manager for AntiGravity")
    subparsers = parser.add_subparsers(dest="command", required=True)

    # list
    list_parser = subparsers.add_parser("list", help="List available iOS simulators")
    list_parser.add_argument("--json", action="store_true", help="Output as JSON")

    # boot
    boot_parser = subparsers.add_parser("boot", help="Boot a simulator and open DeviceHub/Simulator GUI")
    boot_parser.add_argument("--device", "-d", help="Device name (e.g. 'iPhone 17 Pro') or UDID")
    boot_parser.add_argument("--no-gui", action="store_true", help="Do not open DeviceHub graphical interface")

    # run
    run_parser = subparsers.add_parser("run", help="Boot simulator and run Flutter app")
    run_parser.add_argument("--project-dir", "-p", default=".", help="Path to Flutter project root (default: current directory)")
    run_parser.add_argument("--device", "-d", help="Device name (e.g. 'iPhone 17 Pro') or UDID")
    run_parser.add_argument("--no-gui", action="store_true", help="Do not open DeviceHub graphical interface")
    run_parser.add_argument("flutter_args", nargs=argparse.REMAINDER, help="Additional arguments to pass to flutter run")

    args = parser.parse_args()

    if args.command == "list":
        devices = get_available_devices()
        if args.json:
            print(json.dumps(devices, indent=2))
        else:
            print(f"{'STATE':<10} {'NAME':<24} {'RUNTIME':<12} {'UDID'}")
            print("-" * 75)
            for d in devices:
                print(f"{d['state']:<10} {d['name']:<24} {d['runtime']:<12} {d['udid']}")

    elif args.command == "boot":
        device, was_booted = find_target_device(args.device)
        print(f"Target device: {device['name']} ({device['udid']}) [{device['runtime']}]")
        if not was_booted:
            boot_device(device, wait=True)
        else:
            print(f"Device {device['name']} is already booted.")

        if not args.no_gui:
            print("Launching graphical interface (DeviceHub)...")
            open_gui()

        print(f"\nDevice ready. You can now target it with:\n  flutter run -d {device['udid']}")

    elif args.command == "run":
        device, was_booted = find_target_device(args.device)
        print(f"Target device: {device['name']} ({device['udid']}) [{device['runtime']}]")
        if not was_booted:
            boot_device(device, wait=True)
        else:
            print(f"Device {device['name']} is already booted.")

        if not args.no_gui:
            print("Launching graphical interface (DeviceHub)...")
            open_gui()

        project_dir = os.path.abspath(args.project_dir)
        extra_args = [a for a in args.flutter_args if a != "--"]
        run_app_on_device(project_dir, device["udid"], extra_args)


if __name__ == "__main__":
    main()
