"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.resetParticipantPassword = void 0;
const admin = require("firebase-admin");
const https_1 = require("firebase-functions/v2/https");
admin.initializeApp();
const db = admin.firestore();
const auth = admin.auth();
const PARTICIPANT_EMAIL_DOMAIN = "participant.kiosk.local";
async function assertCanManageParticipant(uid, clientId) {
    var _a;
    const caller = await db.collection("users").doc(uid).get();
    if (!caller.exists) {
        throw new https_1.HttpsError("permission-denied", "User profile not found.");
    }
    const data = caller.data();
    const role = data.role;
    if (role === "admin") {
        return;
    }
    if (role !== "physician") {
        throw new https_1.HttpsError("permission-denied", "Physician or admin role required.");
    }
    if (data.clientId === clientId) {
        return;
    }
    const physicianId = data.physicianId;
    if (physicianId) {
        const physician = await db.collection("physicians").doc(physicianId).get();
        if (physician.exists && ((_a = physician.data()) === null || _a === void 0 ? void 0 : _a.clientId) === clientId) {
            return;
        }
    }
    throw new https_1.HttpsError("permission-denied", "Participant is not in your organization.");
}
/**
 * Resets a patient's Firebase Auth password to their phone number and sets
 * mustResetPassword so MindCheck forces a new password on next login.
 *
 * Required because the client SDK cannot update another user's password after
 * they have changed it (secondary-app sign-in with phone password fails).
 */
exports.resetParticipantPassword = (0, https_1.onCall)(async (request) => {
    var _a, _b, _c;
    if (!request.auth) {
        throw new https_1.HttpsError("unauthenticated", "Sign in required.");
    }
    const participantId = (_a = request.data) === null || _a === void 0 ? void 0 : _a.participantId;
    if (!participantId || !/^\d{6,15}$/.test(participantId)) {
        throw new https_1.HttpsError("invalid-argument", "participantId must be 6–15 digits.");
    }
    const participant = await db
        .collection("participants")
        .doc(participantId)
        .get();
    if (!participant.exists) {
        throw new https_1.HttpsError("not-found", "Participant not found.");
    }
    const clientId = (_b = participant.data()) === null || _b === void 0 ? void 0 : _b.clientId;
    if (!clientId) {
        throw new https_1.HttpsError("failed-precondition", "Participant has no clientId.");
    }
    await assertCanManageParticipant(request.auth.uid, clientId);
    let uid = ((_c = participant.data()) === null || _c === void 0 ? void 0 : _c.authUid) || "";
    if (!uid) {
        try {
            const user = await auth.getUserByEmail(`${participantId}@${PARTICIPANT_EMAIL_DOMAIN}`);
            uid = user.uid;
        }
        catch (_d) {
            throw new https_1.HttpsError("not-found", "No login account found for this participant.");
        }
    }
    await auth.updateUser(uid, { password: participantId });
    await db.collection("users").doc(uid).set({ mustResetPassword: true }, { merge: true });
    return { ok: true };
});
//# sourceMappingURL=index.js.map