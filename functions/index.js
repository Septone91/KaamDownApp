const functions = require("firebase-functions");
const admin = require("firebase-admin");
const crypto = require("crypto");
const { beforeUserCreated } = require("firebase-functions/v2/identity");

admin.initializeApp();

const TOMBSTONE_SALT = process.env.TOMBSTONE_SALT || "fallback_salt_for_kaamdown";

function hashIdentifier(value) {
  return crypto.createHmac('sha256', TOMBSTONE_SALT).update(value.toLowerCase().trim()).digest('hex');
}

exports.makeAdmin = functions.https.onCall(async (data, context) => {
  if (!context.auth || context.auth.token.admin !== true) {
    throw new functions.https.HttpsError("permission-denied", "Only existing admins can make other users admins.");
  }

  const targetUid = data.uid;
  if (!targetUid) {
    throw new functions.https.HttpsError("invalid-argument", "The function must be called with a valid uid.");
  }

  try {
    await admin.auth().setCustomUserClaims(targetUid, { admin: true });
    await admin.firestore().collection("admins").doc(targetUid).set({ isAdmin: true }, { merge: true });
    return { message: `Successfully made user ${targetUid} an admin.` };
  } catch (error) {
    console.error("Error setting custom claims:", error);
    throw new functions.https.HttpsError("internal", error.message);
  }
});

exports.deleteAccount = functions.https.onCall(async (data, context) => {
  if (!context.auth) {
    throw new functions.https.HttpsError("unauthenticated", "User must be signed in to delete their account.");
  }

  const uid = context.auth.uid;
  const db = admin.firestore();

  try {
    const userSnap = await db.collection("users").doc(uid).get();
    const userData = userSnap.data();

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

    // 0. Tombstoning
    if (userData) {
      const email = userData.email;
      const phone = userData.phone;
      const tombstone = {
        deletedAt: admin.firestore.FieldValue.serverTimestamp(),
        lastContractorRating: userData.contractorRating || 0,
        lastClientRating: userData.clientRating || 0,
        totalReviews: (userData.contractorReviewCount || 0) + (userData.clientReviewCount || 0),
        reason: 'user_requested',
      };
      
      if (email) {
        batch.set(db.collection('account_tombstones').doc(hashIdentifier(email)), tombstone);
        batchCount++;
      }
      if (phone) {
        batch.set(db.collection('account_tombstones').doc(hashIdentifier(phone)), tombstone);
        batchCount++;
      }
    }

    // 1. Delete active jobs
    for (const doc of jobsSnapshot.docs) {
      if (doc.data().status !== "completed" && doc.data().status !== "historical") {
        batch.delete(doc.ref);
        batchCount++;
        if (batchCount >= 490) await commitBatch();
      }
    }

    // 2. Delete received reviews
    for (const doc of reviewsSnapshot.docs) {
      batch.delete(doc.ref);
      batchCount++;
      if (batchCount >= 490) await commitBatch();
    }

    // 3. Delete available_contractors document
    batch.delete(db.collection("available_contractors").doc(uid));
    batchCount++;
    if (batchCount >= 490) await commitBatch();

    // 4. Delete user document
    batch.delete(db.collection("users").doc(uid));
    batchCount++;
    if (batchCount >= 490) await commitBatch();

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

exports.suspendUser = functions.https.onCall(async (data, context) => {
  if (!context.auth || context.auth.token.admin !== true) {
    throw new functions.https.HttpsError("permission-denied", "Only admins can suspend users.");
  }

  const targetUid = data.userId;
  const isSuspended = data.isSuspended;
  if (!targetUid || isSuspended === undefined) {
    throw new functions.https.HttpsError("invalid-argument", "Missing userId or isSuspended flag.");
  }

  const db = admin.firestore();

  try {
    const newStatus = isSuspended ? 'suspended' : 'active';
    await db.collection("users").doc(targetUid).update({ status: newStatus });

    const userSnap = await db.collection("users").doc(targetUid).get();
    const userData = userSnap.data();
    
    if (userData) {
      const email = userData.email;
      const phone = userData.phone;
      
      const batch = db.batch();
      if (isSuspended) {
        if (email) {
          batch.set(db.collection('banned_identifiers').doc(hashIdentifier(email)), {
            bannedAt: admin.firestore.FieldValue.serverTimestamp(),
            reason: 'admin_suspended',
            originalUid: targetUid
          });
        }
        if (phone) {
          batch.set(db.collection('banned_identifiers').doc(hashIdentifier(phone)), {
            bannedAt: admin.firestore.FieldValue.serverTimestamp(),
            reason: 'admin_suspended',
            originalUid: targetUid
          });
        }
      } else {
        // Untombstone: Remove identifiers from banned list when restoring
        if (email) {
          batch.delete(db.collection('banned_identifiers').doc(hashIdentifier(email)));
        }
        if (phone) {
          batch.delete(db.collection('banned_identifiers').doc(hashIdentifier(phone)));
        }
      }
      await batch.commit();
    }
    return { message: `User status updated to ${newStatus}.` };
  } catch (error) {
    console.error("Error suspending user:", error);
    throw new functions.https.HttpsError("internal", error.message);
  }
});

exports.checkBannedUser = beforeUserCreated(async (event) => {
  const email = event.data.email?.toLowerCase().trim();
  const phone = event.data.phoneNumber;

  const checks = [];
  if (email) checks.push(hashIdentifier(email));
  if (phone) checks.push(hashIdentifier(phone));
  
  if (checks.length === 0) return; // allow anonymous/OAuth-only without email/phone
  
  const snap = await admin.firestore()
    .collection('banned_identifiers')
    .where(admin.firestore.FieldPath.documentId(), 'in', checks)
    .limit(1)
    .get();
    
  if (!snap.empty) {
    const { HttpsError } = require('firebase-functions/v2/https');
    throw new HttpsError('permission-denied', 'This account has been restricted.');
  }
});

exports.aggregateReview = functions.firestore
  .document('reviews/{reviewId}')
  .onCreate(async (snap, context) => {
    const review = snap.data();
    const db = admin.firestore();

    if (!review.reviewerId || !review.revieweeId || !review.jobId) {
      return null;
    }

    // Check pairwise throttling
    const existingReviews = await db.collection('reviews')
      .where('reviewerId', '==', review.reviewerId)
      .where('revieweeId', '==', review.revieweeId)
      .get();
      
    if (existingReviews.size > 2) {
      // Flag for collusion
      await db.collection('users').doc(review.revieweeId).update({
        flaggedForCollusion: true
      });
      console.log(`Collusion flagged between ${review.reviewerId} and ${review.revieweeId}`);
      return null; // Stop processing rating
    }

    // Calculate rating
    await db.runTransaction(async (transaction) => {
      const userRef = db.collection('users').doc(review.revieweeId);
      const userDoc = await transaction.get(userRef);

      if (!userDoc.exists) return;
      const userData = userDoc.data();

      const isClientReviewingContractor = review.isClientReviewingContractor;
      const reviewAvg = review.averageRating || 0;

      const reviewCountField = isClientReviewingContractor ? 'contractorReviewCount' : 'clientReviewCount';
      const averageRatingField = isClientReviewingContractor ? 'contractorRating' : 'clientRating';

      const currentCount = userData[reviewCountField] || 0;
      const currentAvg = userData[averageRatingField] || 0.0;

      const newCount = currentCount + 1;
      const newAvg = ((currentAvg * currentCount) + reviewAvg) / newCount;

      transaction.update(userRef, {
        [reviewCountField]: newCount,
        [averageRatingField]: newAvg,
      });

      // Update available_contractors if applicable
      if (isClientReviewingContractor && userData.isAvailable === true) {
        const availableRef = db.collection('available_contractors').doc(review.revieweeId);
        const availableDoc = await transaction.get(availableRef);
        if (availableDoc.exists) {
          transaction.update(availableRef, {
            [reviewCountField]: newCount,
            [averageRatingField]: newAvg,
          });
        }
      }
    });

    return null;
});
