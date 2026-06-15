# Participants (automatic registration)

Participants belong to a **client** (organization), not a single physician.  
All physicians under that client see the same participant list.

## Android kiosk (primary flow)

1. Physician signs in on the kiosk.
2. Participant enters their ID and starts a session.
3. If the ID is new, a `participants/{id}` document is **created automatically**.
4. The participant appears on the **physician dashboard** without manual registration.

Physicians can then **edit display names** or **delete** participants from the dashboard (⋮ menu on each row).

## Firestore document shape

Collection: `participants`  
Document ID: participant ID (e.g. `P-001`)

```json
{
  "clientId": "YOUR_CLIENT_ID",
  "displayName": "",
  "createdAt": "<server timestamp>"
}
```

`displayName` is optional and can be set from the physician dashboard.

## Manual creation (optional)

Only needed for pre-seeding IDs in Firebase Console before first kiosk use:

```json
{
  "clientId": "YOUR_CLIENT_ID",
  "displayName": "Optional name",
  "createdAt": "<server timestamp>"
}
```

Do **not** set `physicianId` (legacy field; no longer used).

## Deploy Firestore rules

After pulling participant edit/delete changes, deploy rules:

```bash
firebase deploy --only firestore:rules
```
