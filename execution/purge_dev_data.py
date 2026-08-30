import os
import sys
import firebase_admin
from firebase_admin import credentials, firestore, auth

# Define the collections to wipe out
COLLECTIONS_TO_PURGE = ["users", "jobs", "reports", "reviews", "available_contractors"]

def initialize_firebase():
    """Initializes the Firebase Admin SDK."""
    print("Initializing Firebase Admin SDK...")
    # Check for credentials.json in the current or parent directory
    cred_path = None
    if os.path.exists("credentials.json"):
        cred_path = "credentials.json"
    elif os.path.exists("../credentials.json"):
        cred_path = "../credentials.json"

    try:
        if cred_path:
            print(f"Using service account credentials from {cred_path}")
            cred = credentials.Certificate(cred_path)
            firebase_admin.initialize_app(cred)
        else:
            print("No credentials.json found. Falling back to Application Default Credentials.")
            print("If this fails, ensure you have run 'gcloud auth application-default login'.")
            firebase_admin.initialize_app()
    except Exception as e:
        print(f"Failed to initialize Firebase: {e}")
        sys.exit(1)

def get_admin_uids():
    """Fetches a list of UIDs for users with the 'admin' custom claim."""
    print("Finding admin users to preserve...")
    admin_uids = []
    try:
        page = auth.list_users()
        while page:
            for user in page.users:
                if user.custom_claims and user.custom_claims.get('admin') == True:
                    admin_uids.append(user.uid)
            page = page.get_next_page()
        print(f"Found {len(admin_uids)} admin account(s).")
    except Exception as e:
        print(f"Error fetching admin users: {e}")
    return admin_uids

def purge_firestore_collections(db, admin_uids):
    """Deletes all documents in the specified Firestore collections."""
    for collection_name in COLLECTIONS_TO_PURGE:
        print(f"\nPurging Firestore collection: '{collection_name}'...")
        docs = db.collection(collection_name).limit(500).stream()
        deleted_count = 0
        
        while True:
            batch = db.batch()
            count_in_batch = 0
            
            for doc in docs:
                if collection_name == "users" and doc.id in admin_uids:
                    continue
                batch.delete(doc.reference)
                count_in_batch += 1
                
            if count_in_batch == 0:
                break
                
            batch.commit()
            deleted_count += count_in_batch
            # Fetch the next batch
            docs = db.collection(collection_name).limit(500).stream()
            
        print(f"Deleted {deleted_count} documents from '{collection_name}'.")

def purge_auth_users(admin_uids):
    """Deletes all users from Firebase Authentication, except admins."""
    print("\nPurging Firebase Auth users...")
    try:
        # Fetch all users (pagination handles up to 1000 at a time)
        page = auth.list_users()
        while page:
            uids = [user.uid for user in page.users if user.uid not in admin_uids]
            if uids:
                result = auth.delete_users(uids)
                print(f"Deleted {result.success_count} auth users.")
                if result.failure_count > 0:
                    print(f"Failed to delete {result.failure_count} auth users.")
                    for err in result.errors:
                        print(f"  Error: {err.reason}")
            # Get next page
            page = page.get_next_page()
    except Exception as e:
        print(f"Error purging auth users: {e}")

def main():
    print("WARNING: This script will DELETE ALL DATA in the following collections:")
    print(f"  {COLLECTIONS_TO_PURGE}")
    print("And it will DELETE ALL USERS in Firebase Authentication.")
    
    confirm = input("\nAre you sure you want to proceed? (yes/no): ")
    if confirm.lower().strip() != 'yes':
        print("Operation cancelled.")
        sys.exit(0)
        
    initialize_firebase()
    db = firestore.client()
    
    admin_uids = get_admin_uids()
    purge_firestore_collections(db, admin_uids)
    purge_auth_users(admin_uids)
    
    print("\nPurge complete! Your environment is now clean.")

if __name__ == "__main__":
    main()
