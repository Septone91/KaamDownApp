import argparse
import re
import os
import json
from datetime import datetime

PUBSPEC_PATH = "app/pubspec.yaml"
HISTORY_PATH = "VERSION_HISTORY.md"

def get_current_version():
    with open(PUBSPEC_PATH, 'r') as f:
        content = f.read()
    match = re.search(r'^version:\s*(\d+\.\d+\.\d+)\+(\d+)', content, re.MULTILINE)
    if match:
        return match.group(1), int(match.group(2))
    return None, None

def set_version(new_version, new_build):
    with open(PUBSPEC_PATH, 'r') as f:
        content = f.read()
    new_content = re.sub(
        r'^version:\s*(\d+\.\d+\.\d+)\+(\d+)',
        f'version: {new_version}+{new_build}',
        content,
        flags=re.MULTILINE
    )
    with open(PUBSPEC_PATH, 'w') as f:
        f.write(new_content)

def bump_version(part):
    ver, build = get_current_version()
    if not ver:
        print("Could not find version in pubspec.yaml")
        return
    
    major, minor, patch = map(int, ver.split('.'))
    if part == 'major':
        major += 1
        minor = 0
        patch = 0
    elif part == 'minor':
        minor += 1
        patch = 0
    elif part == 'patch':
        patch += 1
        
    new_version = f"{major}.{minor}.{patch}"
    new_build = build + 1
    
    set_version(new_version, new_build)
    print(f"Bumped version to {new_version}+{new_build}")
    return new_version, new_build

def add_history_note(version, build, notes, min_supported):
    date_str = datetime.now().strftime('%Y-%m-%d')
    entry = f"""
## v{version} (Build {build})
- **Date:** {date_str}
- **Minimum Supported Version:** {min_supported}
- **Notes:**
  - {notes}
"""
    with open(HISTORY_PATH, 'r') as f:
        content = f.read()
        
    # Insert right after the header
    new_content = re.sub(
        r'(# Version History\n\n.*?\n\n)',
        rf'\1{entry}',
        content,
        flags=re.DOTALL
    )
    
    with open(HISTORY_PATH, 'w') as f:
        f.write(new_content)
    print("Added entry to VERSION_HISTORY.md")

def get_min_supported_from_history():
    if not os.path.exists(HISTORY_PATH):
        return "1.0.0"
    with open(HISTORY_PATH, 'r') as f:
        content = f.read()
    match = re.search(r'\*\*Minimum Supported Version:\*\*\s*([\d\.]+)', content)
    if match:
        return match.group(1)
    return "1.0.0"

def get_latest_notes_from_history():
    if not os.path.exists(HISTORY_PATH):
        return ""
    with open(HISTORY_PATH, 'r') as f:
        content = f.read()
    # match the first ## block
    match = re.search(r'## v.*?Notes:\*\*(.*?)(?=## v|\Z)', content, re.DOTALL)
    if match:
        # clean up bullet points
        notes = match.group(1).strip()
        return notes
    return ""

def print_config():
    ver, build = get_current_version()
    min_supported = get_min_supported_from_history()
    notes = get_latest_notes_from_history()
    
    # Clean up notes array for JSON string
    notes_clean = "\n".join([line.strip().replace('- ', '• ') for line in notes.split('\n') if line.strip()])
    
    config = {
        "latest_version": ver,
        "min_supported_version": min_supported,
        "build_number": build,
        "ios_store_url": "https://apps.apple.com/app/...",
        "android_store_url": "https://play.google.com/store/apps/details?id=com.example.app",
        "release_notes": notes_clean
    }
    print(json.dumps(config, indent=2))

def push_firestore():
    try:
        import firebase_admin
        from firebase_admin import credentials, firestore
    except ImportError:
        print("firebase-admin python package not installed. Run 'pip install firebase-admin'")
        return

    if not os.path.exists('credentials.json'):
        print("credentials.json not found in root directory.")
        return

    ver, build = get_current_version()
    min_supported = get_min_supported_from_history()
    notes = get_latest_notes_from_history()
    notes_clean = "\n".join([line.strip().replace('- ', '• ') for line in notes.split('\n') if line.strip()])

    if not firebase_admin._apps:
        cred = credentials.Certificate('credentials.json')
        firebase_admin.initialize_app(cred)

    db = firestore.client()
    doc_ref = db.collection('app_config').document('version')
    doc_ref.set({
        "latest_version": ver,
        "min_supported_version": min_supported,
        "build_number": build,
        "ios_store_url": "https://apps.apple.com/app/...",
        "android_store_url": "https://play.google.com/store/apps/details?id=com.example.app",
        "release_notes": notes_clean,
        "updated_at": firestore.SERVER_TIMESTAMP
    }, merge=True)
    print("Successfully pushed to Firestore -> app_config/version")

if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--status', action='store_true')
    parser.add_argument('--bump', choices=['patch', 'minor', 'major'])
    parser.add_argument('--notes', type=str)
    parser.add_argument('--min-version', type=str)
    parser.add_argument('--print-config', action='store_true')
    parser.add_argument('--push-firestore', action='store_true')
    parser.add_argument('--init-firestore', action='store_true')
    args = parser.parse_args()

    ver, build = get_current_version()

    if args.status:
        print(f"Current version: {ver}+{build}")
        print(f"Min supported version: {get_min_supported_from_history()}")
    elif args.bump:
        new_ver, new_build = bump_version(args.bump)
        if args.notes:
            min_v = args.min_version if args.min_version else get_min_supported_from_history()
            add_history_note(new_ver, new_build, args.notes, min_v)
    elif args.notes and not args.bump:
        min_v = args.min_version if args.min_version else get_min_supported_from_history()
        add_history_note(ver, build, args.notes, min_v)
    elif args.print_config:
        print_config()
    elif args.push_firestore or args.init_firestore:
        push_firestore()
