// Run this script locally using node to bootstrap the first admin user
// Make sure to replace YOUR_PROJECT_ID and the service account path if needed
// or run it in an environment with GOOGLE_APPLICATION_CREDENTIALS set.
// You can also use `firebase functions:shell` to mock an admin call.

const admin = require("firebase-admin");

// Initialize with application default credentials, which works if you run this 
// from your local terminal authenticated with `gcloud auth application-default login`
// or you can pass a service account key file path to admin.initializeApp({ credential: ... })
admin.initializeApp();

const TARGET_UID = "YOUR_UID_HERE"; // Replace with your actual Firebase User UID

async function bootstrapAdmin() {
  try {
    console.log(`Setting admin claim for ${TARGET_UID}...`);
    await admin.auth().setCustomUserClaims(TARGET_UID, { admin: true });
    
    console.log(`Updating Firestore document for ${TARGET_UID}...`);
    await admin.firestore().collection("admins").doc(TARGET_UID).set(
      { isAdmin: true },
      { merge: true }
    );
    
    console.log("Successfully bootstrapped the admin user.");
  } catch (error) {
    console.error("Error bootstrapping admin:", error);
  } finally {
    process.exit(0);
  }
}

// Ensure you replace TARGET_UID before running this
if (TARGET_UID === "YOUR_UID_HERE") {
  console.error("Please edit bootstrap_admin.js and replace TARGET_UID with your actual UID.");
  process.exit(1);
}

bootstrapAdmin();
