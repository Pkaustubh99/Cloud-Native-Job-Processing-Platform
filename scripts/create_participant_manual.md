# Register a participant (before Android kiosk)

Participants belong to a **client** (organization), not a single physician.  
All physicians under that client see the same participant list.

The Android kiosk **only validates** the ID — it does **not** create participants.

---

## Option A — Admin dashboard

1. **Clients** → your client → **Participants** tab.
2. **Add participant** → enter global ID (e.g. `P-001`).

## Option B — Physician dashboard

1. Sign in to **physician_web**.
2. **Add participant** (bottom-right) → same ID format.
3. All colleagues at your organization will see the same ID in their dashboard.

## Option C — Firebase Console

Collection: `participants`  
Document ID: `P-001`

```json
{
  "clientId": "YOUR_CLIENT_ID",
  "createdAt": "<server timestamp>"
}
```

Do **not** set `physicianId` (legacy field; no longer used).

---

## Migrate existing participants

If older docs only have `physicianId`, add `clientId` from that physician’s `physicians/{id}.clientId` and remove `physicianId`.

---

## Physician `users` document

Physicians need `users/{authUid}` with:

```json
{
  "role": "physician",
  "physicianId": "...",
  "clientId": "SAME_AS_PARTICIPANT",
  "email": "..."
}
```

`clientId` must match participants and is required for dashboard + rules.

---

## Deploy rules after changes

```bash
firebase deploy --only firestore:rules,firestore:indexes
```
