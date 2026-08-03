import * as admin from "firebase-admin";
import { onCall, HttpsError } from "firebase-functions/v2/https";

admin.initializeApp();

const db = admin.firestore();
const auth = admin.auth();

const PARTICIPANT_EMAIL_DOMAIN = "participant.kiosk.local";

async function assertCanManageParticipant(
  uid: string,
  clientId: string
): Promise<void> {
  const caller = await db.collection("users").doc(uid).get();
  if (!caller.exists) {
    throw new HttpsError("permission-denied", "User profile not found.");
  }
  const data = caller.data()!;
  const role = data.role as string | undefined;

  if (role === "admin") {
    return;
  }

  if (role !== "physician") {
    throw new HttpsError("permission-denied", "Physician or admin role required.");
  }

  if (data.clientId === clientId) {
    return;
  }

  const physicianId = data.physicianId as string | undefined;
  if (physicianId) {
    const physician = await db.collection("physicians").doc(physicianId).get();
    if (physician.exists && physician.data()?.clientId === clientId) {
      return;
    }
  }

  throw new HttpsError(
    "permission-denied",
    "Participant is not in your organization."
  );
}

/**
 * Resets a patient's Firebase Auth password to their phone number and sets
 * mustResetPassword so MindCheck forces a new password on next login.
 *
 * Required because the client SDK cannot update another user's password after
 * they have changed it (secondary-app sign-in with phone password fails).
 */
export const resetParticipantPassword = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Sign in required.");
  }

  const participantId = request.data?.participantId as string | undefined;
  if (!participantId || !/^\d{6,15}$/.test(participantId)) {
    throw new HttpsError(
      "invalid-argument",
      "participantId must be 6–15 digits."
    );
  }

  const participant = await db
    .collection("participants")
    .doc(participantId)
    .get();
  if (!participant.exists) {
    throw new HttpsError("not-found", "Participant not found.");
  }

  const clientId = participant.data()?.clientId as string | undefined;
  if (!clientId) {
    throw new HttpsError("failed-precondition", "Participant has no clientId.");
  }

  await assertCanManageParticipant(request.auth.uid, clientId);

  let uid = (participant.data()?.authUid as string | undefined) || "";
  if (!uid) {
    try {
      const user = await auth.getUserByEmail(
        `${participantId}@${PARTICIPANT_EMAIL_DOMAIN}`
      );
      uid = user.uid;
    } catch {
      throw new HttpsError(
        "not-found",
        "No login account found for this participant."
      );
    }
  }

  await auth.updateUser(uid, { password: participantId });
  await db.collection("users").doc(uid).set(
    { mustResetPassword: true },
    { merge: true }
  );

  return { ok: true };
});
