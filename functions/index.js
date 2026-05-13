const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

exports.makeAdmin = functions.https.onCall(async (data, context) => {
  // Check if the request is authenticated and has admin privileges
  if (!context.auth || context.auth.token.admin !== true) {
    throw new functions.https.HttpsError(
      "permission-denied",
      "Only existing admins can make other users admins."
    );
  }

  const targetUid = data.uid;
  if (!targetUid) {
    throw new functions.https.HttpsError(
      "invalid-argument",
      "The function must be called with a valid uid."
    );
  }

  try {
    // Grant the admin custom claim
    await admin.auth().setCustomUserClaims(targetUid, { admin: true });
    
    // Also update the Firestore admin document to reflect the admin status
    await admin.firestore().collection("admins").doc(targetUid).set(
      { isAdmin: true },
      { merge: true }
    );

    return { message: `Successfully made user ${targetUid} an admin.` };
  } catch (error) {
    console.error("Error setting custom claims:", error);
    throw new functions.https.HttpsError("internal", error.message);
  }
});

exports.deleteAccount = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError(
      "unauthenticated",
      "User must be signed in to delete their account."
    );
  }

  const uid = context.auth.uid;
  const db = admin.firestore();

  try {
    const jobsSnapshot = await db.collection("jobs").where("employerId", "==", uid).get();
    const reviewsSnapshot = await db.collection("reviews").where("revieweeId", "==", uid).get();

    let batch = db.batch();
    let batchCount = 0;

    const commitBatch = async () => {
      if (batchCount > 0) {
        await batch.commit();
        batch = db.batch();
        batchCount = 0;
      }
    };

    // 1. Delete active jobs
    for (const doc of jobsSnapshot.docs) {
      if (doc.data().status !== "completed" && doc.data().status !== "historical") {
        batch.delete(doc.ref);
        batchCount++;
        if (batchCount === 500) await commitBatch();
      }
    }

    // 2. Delete received reviews
    for (const doc of reviewsSnapshot.docs) {
      batch.delete(doc.ref);
      batchCount++;
      if (batchCount === 500) await commitBatch();
    }

    // 3. Delete available_contractors document
    batch.delete(db.collection("available_contractors").doc(uid));
    batchCount++;
    if (batchCount === 500) await commitBatch();

    // 4. Delete user document
    batch.delete(db.collection("users").doc(uid));
    batchCount++;
    if (batchCount === 500) await commitBatch();

    // Commit any remaining deletes
    await commitBatch();

    // 5. Delete Auth user
    await admin.auth().deleteUser(uid);

    return { message: "Account successfully deleted." };
  } catch (error) {
    console.error("Error deleting account:", error);
    throw new functions.https.HttpsError("internal", "An error occurred while deleting the account.");
  }
});
