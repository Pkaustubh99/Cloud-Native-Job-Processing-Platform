// Cloud Functions DISABLED — manual physician setup: scripts/create_physician_manual.md
// To re-enable: uncomment IMPLEMENTATION below, restore firebase.json.functions.example, deploy functions.

// ---------------------------------------------------------------------------
// IMPLEMENTATION (commented out)
// ---------------------------------------------------------------------------
// import * as admin from "firebase-admin";
// import { onCall, HttpsError } from "firebase-functions/v2/https";
//
// admin.initializeApp();
//
// const db = admin.firestore();
// const auth = admin.auth();
//
// export const createPhysicianAccount = onCall(async (request) => {
//   if (!request.auth) {
//     throw new HttpsError("unauthenticated", "Sign in required.");
//   }
//
//   const adminDoc = await db.collection("users").doc(request.auth.uid).get();
//   if (!adminDoc.exists || adminDoc.data()?.role !== "admin") {
//     throw new HttpsError("permission-denied", "Admin role required.");
//   }
//
//   const { clientId, email, displayName, temporaryPassword } = request.data as {
//     clientId?: string;
//     email?: string;
//     displayName?: string;
//     temporaryPassword?: string;
//   };
//
//   if (!clientId || !email || !displayName || !temporaryPassword) {
//     throw new HttpsError("invalid-argument", "Missing required fields.");
//   }
//
//   const userRecord = await auth.createUser({
//     email,
//     password: temporaryPassword,
//     displayName,
//   });
//
//   const physicianRef = db.collection("physicians").doc();
//   const defaultVisibility = Object.fromEntries([] as [string, boolean][]);
//
//   await physicianRef.set({
//     clientId,
//     email,
//     displayName,
//     authUid: userRecord.uid,
//     enabledTestIds: ["phq9", "gad7"],
//     metricVisibility: defaultVisibility,
//     createdAt: admin.firestore.FieldValue.serverTimestamp(),
//   });
//
//   await db.collection("users").doc(userRecord.uid).set({
//     role: "physician",
//     physicianId: physicianRef.id,
//     clientId,
//     email,
//   });
//
//   return { physicianId: physicianRef.id, authUid: userRecord.uid };
// });

export {};
