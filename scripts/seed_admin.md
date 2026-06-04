# Seed first admin

## Step 1 — Create login (Authentication, not Firestore)

1. Open [Firebase Console](https://console.firebase.google.com) → project **kiosk-d6c2d** (or yours).
2. Left sidebar → **Build** → **Authentication**.
3. Tab **Users** → **Add user**.
4. Enter email + password → **Add user**.

If you see no users here, you have not added one yet — Step 3 below will not work without this.

---

## Step 2 — Copy the Auth UID

Still under **Authentication** → **Users**:

- Click the user row (or the ⋮ menu → copy).
- Copy the **User UID** (long string like `K7xAbC123...`).

This is **not** the email. The admin app looks up `users/{that UID}` in Firestore.

---

## Step 3 — Create Firestore `users` document

Firestore does **not** list empty collections. You must create the first document yourself.

1. Left sidebar → **Build** → **Firestore Database**.
2. If prompted, choose **Start in test mode** or **production** (you should deploy rules from this repo for real security).
3. You may see **(default)** database and other collections (`clients`, etc.) or an empty database — both are fine.
4. Click **Start collection** (or **+ Add collection** if the DB is empty).
   - **Collection ID:** `users` (exactly, lowercase).
   - Click **Next**.
5. **Document ID:** paste the **UID from Step 2** (do not use auto-ID).
6. Add fields:

| Field | Type | Value |
|-------|------|--------|
| `role` | string | `admin` |
| `email` | string | same email as Step 1 |

7. Click **Save**.

You should now see: **Firestore** → `users` → one document named with your UID.

---

## Step 4 — Sign in to admin app

```bash
cd apps/admin_web && flutter run -d chrome
```

Use the email/password from Step 1.

If you see **“This account is not an admin”**:

- `users` document ID must equal Auth UID exactly.
- Field `role` must be exactly `admin` (string, lowercase).

---

## Step 5 — Clients and physicians

1. In admin dashboard → create a **Client**.
2. Add physicians manually: `scripts/create_physician_manual.md`.

---

## Troubleshooting

| Problem | Fix |
|---------|-----|
| No **Authentication** users | Complete Step 1 first. |
| No **users** collection in Firestore | Normal until Step 3 — use **Start collection** → `users`. |
| Looking under Realtime Database | Use **Firestore Database**, not Realtime Database. |
| Wrong document ID | Document ID must be Auth **UID**, not email. |
| Admin app rejects login | Check `role` field spelling and document path `users/{uid}`. |
