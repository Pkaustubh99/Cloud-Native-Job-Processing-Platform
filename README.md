# Kiosk — Flutter + Firebase

Monorepo for a clinical kiosk system:

| App | Path | Purpose |
|-----|------|---------|
| **Admin dashboard** (web) | `apps/admin_web` | Clients, physicians, metric visibility, full participant data |
| **Physician dashboard** (web) | `apps/physician_web` | Session test selection, filtered participant metrics |
| **Android kiosk** | `apps/android_kiosk` | Physician login → participant ID → sequential MindCheck tests/games |

Shared packages: `kiosk_core`, `kiosk_data`, `kiosk_tests`, `kiosk_test_runner`, `kiosk_l10n`, `kiosk_ui`, `kiosk_mindcheck_ui`.

Reference UI/logic: `mindcheck-pwa/` (React PWA, not imported at runtime).

### Built-in modules (Flutter ports)

| Type | ID | Name |
|------|-----|------|
| Questionnaire | `phq9` | PHQ-9 |
| Questionnaire | `gad7` | GAD-7 |
| Questionnaire | `pss` | Perceived Stress Scale |
| Questionnaire | `rses` | Rosenberg Self-Esteem Scale |
| Game | `gonogo` | Focus Game (Go/No-Go) |
| Game | `attention` | Spatial Span |
| Game | `memory` | Digit Span |
| Game | `counting` | Count Backward (serial 7s) |
| Stub | `asrm` | ASRM (inactive) |

Physicians enable/disable modules per session from the physician dashboard.

---

## Prerequisites

- Flutter 3.41+ (stable)
- Firebase CLI: `npm install -g firebase-tools`

---

## 1. Firebase project

```bash
firebase login
firebase init   # from repo root; select Firestore, Functions, use firebase/ paths
```

Or link an existing project in `.firebaserc`:

```json
{ "projects": { "default": "your-project-id" } }
```

Deploy Firestore only (Cloud Functions are **disabled** for now — no Blaze required):

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

Physicians are registered from the **admin dashboard** (Client → Physicians → **+**). No Cloud Functions or Blaze plan required.

Console fallback: `scripts/create_physician_manual.md`.

---

## 2. Configure Flutter apps

From each app directory, run FlutterFire (replace placeholders in `firebase_options.dart`):

```bash
cd apps/admin_web && flutterfire configure
cd ../physician_web && flutterfire configure
cd ../android_kiosk && flutterfire configure
```

Enable **Email/Password** in Firebase Console → Authentication.

---

## 3. Seed the first admin user

1. Create a user in Firebase Auth (email + password).
2. In Firestore, create `users/{that-user-uid}`:

```json
{
  "role": "admin",
  "email": "admin@example.com"
}
```

Physicians are registered from the admin dashboard under each client. The same email/password works on physician web and Android kiosk.

---

## 4. Generate localizations

```bash
cd packages/kiosk_l10n && flutter gen-l10n
```

---

## 5. Install dependencies & run

```bash
# Shared packages
cd packages/kiosk_l10n && flutter pub get && flutter gen-l10n
cd ../kiosk_core && flutter pub get
cd ../kiosk_data && flutter pub get
cd ../kiosk_tests && flutter pub get
cd ../kiosk_test_runner && flutter pub get
cd ../kiosk_ui && flutter pub get

# Apps
cd ../../apps/admin_web && flutter pub get && flutter run -d chrome
cd ../physician_web && flutter pub get && flutter run -d chrome
cd ../android_kiosk && flutter pub get && flutter run
```

---

## Firestore layout

```
clients/{clientId}
physicians/{physicianId}     → clientId, authUid, enabledTestIds, metricVisibility
participants/{participantId} → global ID, clientId (shared by all physicians at that client)
users/{uid}                  → role: admin | physician
sessions/{sessionId}         → participantId, physicianId, testIds, locale
sessions/{sessionId}/results/{testId} → metrics (items, totalScore, totalDurationMs, …)
```

---

## Next steps

- [ ] Replace `firebase_options.dart` placeholders via `flutterfire configure`
- [ ] Deploy Firestore indexes (`firebase deploy --only firestore:indexes`)
- [ ] Add Hindi PHQ-9 / GAD-7 item text in `kiosk_tests`
- [ ] Implement ASRM when ready (`packages/kiosk_tests/.../asrm_test.dart`, set `isActive: true`)
