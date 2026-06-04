# Create a physician account manually (fallback)

**Prefer the admin dashboard:** open a client → **Physicians** tab → **+** → fill email, display name, and temporary password.

Use this console-only flow only if the dashboard is unavailable. You need the **client ID** from Firestore (`clients` collection) or from the admin dashboard client list.

---

## Step 1 — Firebase Authentication

1. Open [Firebase Console](https://console.firebase.google.com) → your project → **Authentication** → **Users**.
2. **Add user**:
   - Email: physician’s login email
   - Password: temporary password (share securely; they use this on **physician web** and **Android kiosk**)
3. Copy the new user’s **UID** (e.g. `xY7abc...`). You will need it in steps 2 and 3.

---

## Step 2 — Firestore `physicians` document

1. **Firestore** → **Start collection** (if needed) or open `physicians`.
2. **Add document** — use **Auto-ID** or a custom ID (custom ID is what apps use as `physicianId`).
3. Fields:

| Field | Type | Example |
|-------|------|---------|
| `clientId` | string | `abc123` (from `clients/{id}`) |
| `email` | string | `dr.smith@clinic.com` |
| `displayName` | string | `Dr. Smith` |
| `authUid` | string | UID from Step 1 |
| `enabledTestIds` | array | `phq9`, `gad7` |
| `metricVisibility` | map | `{}` (empty = all metrics visible in physician dashboard) |
| `createdAt` | timestamp | (optional) server time |

**Example** (JSON):

```json
{
  "clientId": "YOUR_CLIENT_ID",
  "email": "physician@example.com",
  "displayName": "Dr. Example",
  "authUid": "AUTH_UID_FROM_STEP_1",
  "enabledTestIds": ["phq9", "gad7"],
  "metricVisibility": {},
  "createdAt": "<server timestamp>"
}
```

4. Copy the **physician document ID** (e.g. `phys_abc123`).

---

## Step 3 — Firestore `users` document (login role)

1. Collection: `users`
2. **Document ID** = same as Auth **UID** from Step 1 (not the physician doc ID).
3. Fields:

```json
{
  "role": "physician",
  "physicianId": "PHYSICIAN_DOC_ID_FROM_STEP_2",
  "clientId": "YOUR_CLIENT_ID",
  "email": "physician@example.com"
}
```

---

## Step 4 — Register participants

Before using the Android kiosk, add each participant ID via **admin dashboard → physician → Participants** tab, or see `scripts/create_participant_manual.md`.

---

## Step 5 — Verify

| Check | How |
|-------|-----|
| Auth login | Physician web / Android: email + password from Step 1 |
| Profile link | `physicians.authUid` equals Auth UID |
| Role | `users/{uid}.role` is `physician` |
| Tests | `enabledTestIds` includes `phq9` and `gad7` |
| Admin UI | Admin dashboard → client → physician appears in list |

---

## Checklist (copy when onboarding someone)

```
[ ] Auth user created — UID: _______________
[ ] clients/{clientId} exists — clientId: _______________
[ ] physicians/{physicianId} created — physicianId: _______________
[ ] users/{authUid} with role physician
[ ] Test login on physician_web
[ ] Test login on android_kiosk
```

---

## Later: enable Cloud Functions

When the project is on **Blaze** and you want admin UI “Add physician” back:

1. Uncomment `firebase/functions/src/index.ts`
2. Merge `firebase.json.functions.example` into `firebase.json`
3. `firebase deploy --only functions`
4. Uncomment `createPhysicianAccount` in `packages/kiosk_data/lib/src/physician_repository.dart`
5. Uncomment `_addPhysician` in `apps/admin_web/lib/screens/client_detail_screen.dart`
