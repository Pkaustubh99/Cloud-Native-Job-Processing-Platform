/**
 * One-off local reset when Cloud Functions are not deployed (Spark plan).
 *
 * Usage (from repo root, with Firebase CLI logged in as a project owner):
 *   cd firebase/functions && node scripts/reset_participant_password.mjs <phoneDigits>
 *
 * Requires Application Default Credentials, e.g.:
 *   gcloud auth application-default login
 *   # or: export GOOGLE_APPLICATION_CREDENTIALS=/path/to/serviceAccount.json
 */
import { initializeApp, applicationDefault } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";

const phone = process.argv[2];
if (!phone || !/^\d{6,15}$/.test(phone)) {
  console.error("Usage: node scripts/reset_participant_password.mjs <phoneDigits>");
  process.exit(1);
}

initializeApp({
  credential: applicationDefault(),
  projectId: "kiosk-d6c2d",
});

const auth = getAuth();
const db = getFirestore();

const participant = await db.collection("participants").doc(phone).get();
if (!participant.exists) {
  console.error("Participant not found:", phone);
  process.exit(1);
}

let uid = participant.data()?.authUid || "";
if (!uid) {
  const user = await auth.getUserByEmail(`${phone}@participant.kiosk.local`);
  uid = user.uid;
}

await auth.updateUser(uid, { password: phone });
await db.collection("users").doc(uid).set(
  { mustResetPassword: true },
  { merge: true }
);

console.log(`Reset password for ${phone} (uid=${uid}). mustResetPassword=true.`);
