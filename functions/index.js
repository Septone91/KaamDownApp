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
