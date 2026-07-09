# Participants (kiosk registration)

Participants are registered on the **Android kiosk** after consent.  
Phone number (digits only) is the participant ID and MindCheck login.

## Android kiosk flow

1. Physician signs in on the kiosk.
2. Participant enters phone number.
3. First visit: consent screens → registration (name, age, gender) → password info.
4. Clinician session note → assessment tests.
5. Participant appears on the **physician dashboard** with profile and sessions.

## Firestore document shape

Collection: `participants`  
Document ID: phone number (e.g. `9876543210`)

```json
{
  "clientId": "YOUR_CLIENT_ID",
  "name": "Participant Name",
  "displayName": "Participant Name",
  "age": 22,
  "gender": "male",
  "authUid": "FIREBASE_AUTH_UID",
  "generalConsent": {
    "accepted": true,
    "version": "1.0",
    "recordedAt": "<server timestamp>"
  },
  "researchConsent": {
    "accepted": true,
    "version": "1.0",
    "recordedAt": "<server timestamp>"
  },
  "registeredAt": "<server timestamp>",
  "createdAt": "<server timestamp>"
}
```

## MindCheck login

- **Email:** `{phone}@participant.kiosk.local` (internal; patient uses phone + password in MindCheck app)
- **Password:** same as phone number (shown once on kiosk after registration)

Physicians can **reset password to phone** from the dashboard Profile tab.

## Session notes

Stored on `sessions/{sessionId}` as `note`. Written on kiosk before tests; editable on physician dashboard.

## Deploy Firestore rules

After pulling changes, deploy rules:

```bash
firebase deploy --only firestore:rules
```
