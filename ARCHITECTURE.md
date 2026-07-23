# Kiosk — Architecture & Developer Guide

This repo is the **clinic-facing side** of the depression treatment-response
system. It is a Flutter monorepo containing three apps used by clinic staff and
the shared Dart packages behind them.

This guide is for any developer working in **this repo**. It explains what each
app and file does, how the Kiosk works internally, and how it exchanges data with
the two external services it depends on. It does not document the internals of
those other services — only the boundary this repo talks to.

---

## 1. What this repo is

Three runnable apps (in `apps/`) plus shared libraries (in `packages/`):

| App | Who uses it | What it does |
|-----|-------------|--------------|
| `admin_web` | Project/clinic admin (browser) | Create clinics, generate join codes, create physicians |
| `physician_web` | Doctor/therapist (browser) | See their patients, view all their data, run predictions |
| `android_kiosk` | Clinic tablet | Consent, enroll patients, run in-clinic assessment sessions |

The Kiosk does **not** store data itself. It reads and writes a shared cloud
database (Firebase Firestore + Auth). It also calls a separate ML service over
HTTP to fetch the model and submit trained weights.

---

## 2. The two things this repo talks to (the boundary)

Everything the Kiosk exchanges with the outside world goes through two channels:

### A. Firebase (Firestore + Auth) — the shared database

This is how the Kiosk both **stores clinic data** and **receives patient data**
that was produced elsewhere (the patient's phone app writes into the same
database; the Kiosk reads it back). The Kiosk never calls the phone app directly
— they only meet through Firestore.

Collections the Kiosk reads/writes:

```
clients/{clientId}              ← a clinic (Kiosk writes)
clinicJoinCodes/{CODE}          ← self-registration code → clientId (Kiosk writes)
physicians/{physicianId}        ← doctor account (Kiosk writes)
users/{authUid}                 ← role lookup for any account (Kiosk writes)
participants/{phone}            ← a patient (Kiosk writes)
    ├─ mc_questionnaires/…      ← written by the patient's phone app,
    ├─ mc_ema/…                    READ BACK by the Kiosk to show the doctor
    ├─ mc_journal/…
    └─ mc_games/…
sessions/{sessionId}            ← in-clinic assessment (Kiosk writes)
    └─ results/{testId}
```

`clientId` is the access boundary: every record is stamped with a clinic id, and
a doctor can only read records stamped with their own clinic. The Firestore
security rules (`firebase/firestore.rules`) enforce this — that file is the
single source of truth for who can read/write what.

### B. The ML server — HTTP (fetch model, submit weights)

`packages/kiosk_data/lib/src/federated/federated_client.dart` makes plain HTTP
calls to the ML service:
- `GET /federated/model?layer=…` — download the current global model weights.
- `GET /federated/feature-spec?layer=…` — the feature list + mean/std for a layer.
- `POST /federated/weights` — upload weights this clinic trained locally.

Only model weights cross this channel — never patient data.

---

## 3. The apps, file by file

### `apps/admin_web`
- `lib/screens/admin_home_screen.dart` — clinic list; **New client** creates a
  clinic (which also generates its join code).
- `lib/screens/client_detail_screen.dart` — one clinic: its physicians, patients,
  test buckets. The 🔑 icon shows/regenerates the clinic's join code.
- `lib/screens/join_code_dialog.dart` — displays a generated code with a copy button.
- `lib/app.dart` — gates on `users/{uid}.role == 'admin'`.

### `apps/physician_web`
- `lib/app.dart` — routing: login → register → dashboard, driven by auth state
  and whether a physician profile exists.
- `lib/screens/login_screen.dart` — sign in; link to register.
- `lib/screens/register_screen.dart` — join-code self-registration form.
- `lib/screens/physician_dashboard_screen.dart` — the main screen: participant
  list on the left, and per-patient tabs **Profile / Sessions / MindCheck /
  Prediction**. The person-add icon enrolls a new patient.
- `lib/widgets/mindcheck_panel.dart` — the **MindCheck** tab. Renders the patient
  data the phone app wrote (questionnaires, EMA, journals, games), with tappable
  chips that expand to the per-question detail.
- `lib/widgets/federated_prediction_card.dart` — the **Prediction** tab. Fetches
  the model, builds the feature vector, runs inference on-device, and shows the
  result with honesty banners (what wasn't measured / isn't used yet).

### `apps/android_kiosk`
- `lib/screens/consent_flow_screens.dart` — patient consent capture.
- `lib/screens/registration_screens.dart` — enroll a new patient at the clinic.
- `lib/screens/session_flow_screen.dart` — run an assessment session; enrolls the
  participant at the start via the shared repository.
- `lib/screens/login_screen.dart` — physician signs in on the tablet.

---

## 4. The shared packages, file by file

### `packages/kiosk_core` — models + pure logic (no Firebase)
- `lib/src/models/client.dart` — `Client` model (carries `joinCode`).
- `lib/src/models/session.dart`, `user_profile.dart` — other domain models.
- `lib/src/ml/federated_mlp.dart` — the **on-device 2-neuron MLP**. `predict()`
  runs the forward pass; `_standardize()` maps a missing feature (NaN) to the
  population mean so "not measured" can't skew the result. The weight layout here
  must match what the ML server sends.

### `packages/kiosk_data` — everything touching Firestore/Auth
- `collections.dart` — Firestore collection-name constants.
- `client_repository.dart` — create clinics; generate/regenerate join codes.
- `physician_self_registration.dart` — join-code signup (see §5).
- `admin_physician_registration.dart` — admin-created physician (uses a secondary
  Firebase app so the admin isn't signed out).
- `participant_repository.dart` + `participant_auth_registration.dart` — enroll a
  patient: creates their Auth login and Firestore records.
- `physician_repository.dart` — reads the physician profile. `watchByAuthUid` is a
  live stream, so a just-registered doctor lands on the dashboard without a reload.
- `mindcheck_repository.dart` — **reads patient data back** from the `mc_*`
  subcollections and parses it into day-cards for the dashboard (handles the
  various date formats and the per-question detail).
- `session_repository.dart` — in-clinic assessment sessions.
- `federated/federated_client.dart` — HTTP client for the ML server (§2B).
- `federated/mindcheck_feature_builder.dart` — turns a patient's questionnaire +
  MindCheck data (from Firestore) into the model's input feature vector.
- `federated/federated_prediction_service.dart` — orchestrates fetch-model →
  build-features → predict; computes confidence and which inputs were ignored.

### `packages/kiosk_ui` — shared widgets
- `lib/src/participant_profile_panel.dart` — patient profile incl. their MindCheck
  login credentials and a reset-password action.

### `firebase/firestore.rules`
The security rules. Defines every access rule (who can create a physician, who can
read a patient's data, why a join code can be resolved but not listed). Read this
to understand the access model.

---

## 5. Account & data flows this repo owns

The Kiosk is where clinics, physicians, and patients are created. The chain:

1. **Admin creates a clinic** (`admin_home_screen` → `client_repository.create()`)
   → writes `clients/{id}` with a generated `joinCode`, and `clinicJoinCodes/{CODE}`
   pointing back at it. The code is shown to the admin to hand to therapists.

2. **A physician self-registers** (`register_screen` →
   `physician_self_registration.register()`):
   - creates their Auth account,
   - resolves the join code → clinic (`clinicJoinCodes/{CODE}`),
   - writes `physicians/{id}` (with `clientId` **taken from the code**, never from
     user input) and `users/{uid}` with `role: physician`.
   The clinic binding comes from the code so nobody can join a clinic they weren't
   given a code for; the rules enforce the same thing server-side.
   *(An admin can alternatively create a physician directly via
   `admin_physician_registration`.)*

3. **A physician enrolls a patient** (dashboard person-add, or the Android kiosk at
   session start → `participant_repository.registerParticipant()`):
   - creates the patient's Auth login (email `{phone}@participant.kiosk.local`,
     password = phone number),
   - writes `participants/{phone}` (with `clientId`) and `users/{uid}` with
     `role: patient`.
   The patient can now sign into the phone app with that phone number, and the data
   they produce there flows back into their `participants/{phone}/mc_*`
   subcollections — which this repo reads in the MindCheck tab.

---

## 6. How a prediction is produced

In the Prediction tab (`federated_prediction_card.dart`):
1. `federated_prediction_service.dart` picks a **layer** based on what data the
   patient has (e.g. `questionnaire`, `questionnaire+ema`).
2. It calls the ML server for that layer's feature-spec and model weights.
3. `mindcheck_feature_builder.dart` assembles the feature vector from Firestore.
4. `federated_mlp.dart` runs the forward pass **on-device** — the raw features
   never leave the Kiosk.
5. The card shows the probability, a confidence level (capped by how much was
   actually measured), and notes about missing or unused inputs.

Clinics can also train the MLP locally on their own labeled patients and upload
only the weights (`POST /federated/weights`) — that is the federated-learning
contribution path.

---

## 7. Running the apps

```bash
export PATH="$HOME/flutter/bin:$PATH"
cd apps/physician_web && flutter run -d chrome
cd apps/admin_web     && flutter run -d chrome
cd apps/android_kiosk && flutter run -d chrome   # or on a device
```

The ML server must be reachable at the URL configured for `federated_client.dart`
for the Prediction tab to work.

---

## 8. Notes for whoever picks this up

- The current global model gives **zero weight to the MindCheck features** (its
  warm start had no patients with that data). MindCheck data is collected and
  shown, but does not yet move a prediction — the dashboard says so. The present
  purpose is data collection, not clinical prediction.
- **EEG** is not wired in yet; the plan is to attach it to a Kiosk session.
- Patient password = phone number (an initial credential, not secret).
- The join-code signup flow is under review — the team may add per-physician
  approval. See the header comment in `physician_self_registration.dart`.
