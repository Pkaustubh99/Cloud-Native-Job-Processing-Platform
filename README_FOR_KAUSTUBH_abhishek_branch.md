# Hey Kaustubh — what's on the `abhishek` branch

This is a friendly walk-through of everything I added on the **`abhishek`** branch,
written so you can read top-to-bottom and pick it up. I only touched this branch —
your `main` and `documentation` are exactly as you left them, and I made **no
commits** (the changes are just sitting in the working tree for you to review).

In one line: **I added the ML prediction + federated learning to the Kiosk, and
wired a "Prediction" tab on the physician dashboard.**

---

## 1. The big picture (how the whole thing fits together)

There are three apps:

- **MindCheck** — the patient's phone app (I built this separately). The patient logs
  in and does daily **EMA + journal + games**. This gets saved to Firebase.
- **Kiosk** — your app, the tablet at the clinic. Does the questionnaire, and now
  also **runs the prediction** and shows it to the doctor.
- **Server** — a small Python service in the cloud. It holds the shared "brain"
  (the model) and combines what every clinic learns.

The flow, in plain words:

```
Patient at home:   MindCheck  →  saves EMA/journal/games to Firebase
At the clinic:     Kiosk      →  questionnaire + reads the patient's MindCheck data
                                 →  runs the model ON THE TABLET
                                 →  shows "78% chance of response" to the doctor
In the background:  Kiosk      →  trains the tiny model on its own patients
                                 →  sends only WEIGHTS (numbers) to the server
                   Server      →  averages all clinics' weights → smarter model
                                 →  sends it back to every Kiosk
```

**Important idea:** the patient's raw data **never leaves the clinic**. For a
prediction, the model runs on the tablet. For learning, only weights (plain numbers)
go to the server. That's what "federated learning" means here — privacy + shared
learning.

---

## 2. How MindCheck connects to your Kiosk (the link)

We already agreed on this and it's working:

- You create the patient's login at registration:
  `email = <phoneDigits>@participant.kiosk.local`, `password = phoneDigits`.
- You store the link as `users/{uid}` → `{ participantId, phone, clientId, role }`,
  where `participantId` = the phone digits.
- MindCheck logs in with the same phone + password, reads `users/{uid}.participantId`,
  and writes the patient's daily data under:

```
participants/{participantId}
  ├─ mc_ema/{date-timeOfDay}      ← daily mood check-ins
  ├─ mc_journal/{entryId}         ← journal entries
  ├─ mc_games/{timestamp-type}    ← game scores
  └─ mc_summary/{from_to}         ← a journal digest for a visit window
```

So on the Kiosk, to get a patient's home data, you just read those `mc_*`
subcollections under their `participants/{participantId}`. My feature builder
(below) does exactly that for you.

> ⚠️ One thing to sort on the shared Firebase project (`kiosk-d6c2d`): the rules
> must allow a patient to read/write **only their own** `mc_*` data. I wrote the
> secure version in the MindCheck repo (`mindcheck-pwa/firestore.rules`) — it needs
> to be **merged into your rules file** (not replace it), then published. The
> ownership check is `users/{uid}.participantId == pid`.

---

## 3. What I added on the Kiosk (the files)

### The model (runs on the tablet)
`packages/kiosk_core/lib/src/ml/federated_mlp.dart`
- A tiny neural network (2 hidden neurons). It's just ~45 numbers ("weights").
- Can **predict** (given features → a 0-to-1 probability) and **train** (learn from
  the clinic's own patients). Pure Dart, no dependencies, runs instantly on a tablet.

### Talking to the server
`packages/kiosk_data/lib/src/federated/federated_client.dart`
- Simple HTTP client with 3 calls (details in section 4).

### Building the features
`packages/kiosk_data/lib/src/federated/mindcheck_feature_builder.dart`
- Reads the patient's `mc_ema` / `mc_journal` / `mc_games` from Firebase, plus the
  questionnaire you pass in, and builds the exact list of numbers the model needs.

### Tying it together (the one thing you call)
`packages/kiosk_data/lib/src/federated/federated_prediction_service.dart`
- `predictForParticipant(...)` → runs the whole prediction on the tablet.
- `contributeLocalTraining(...)` → trains locally and uploads weights only.

### The dashboard UI (already wired)
- `apps/physician_web/lib/widgets/federated_prediction_card.dart` — a card that shows
  the prediction.
- `apps/physician_web/lib/screens/physician_dashboard_screen.dart` — I added a
  **"Prediction" tab** (3rd tab) that shows the card for the selected participant.

Also: added `http: ^1.2.0` to `kiosk_data/pubspec.yaml`, and exported the new files
from the package barrels.

**Why the files sit where they do:** `federated_mlp.dart` is in `kiosk_core` because
it's pure math (no Firebase/HTTP) — reusable and testable. The rest is in `kiosk_data`
because it touches Firestore/HTTP (that package's job). Matches your existing layout.

---

## 3b. The prediction data flow — step by step (with the actual data shapes)

```
[Doctor taps "Generate" on the Prediction tab]
        │
        ▼
FederatedPredictionService.predictForParticipant(participantId, questionnaire, daysSinceV1)
        │
        │ (a) GET /federated/feature-spec?layer=questionnaire+ema
        │        ← { featureNames[20], featureMean[20], featureStd[20], weightCount:45 }
        │ (b) GET /federated/model?layer=questionnaire+ema
        │        ← { version, weights[45] }
        ▼
FederatedMlp.fromWeights(inputDim:20, weights[45], mean[20], std[20])
        │        unflattens weights → W1[20][2], b1[2], W2[2][1], b2[1]
        ▼
MindcheckFeatureBuilder.build(participantId, questionnaire, daysSinceV1)
        │        reads Firestore: participants/{id}/mc_ema, mc_journal, mc_games  (.get())
        │        + the questionnaire values you pass in
        │        → returns List<double> of length 20 (fixed order)
        ▼
model.predict(features)   →   standardize → 2 ReLU neurons → 1 sigmoid → 0..1
        ▼
DashboardPrediction { probability, confidenceLevel, layerUsed, modelVersion }
        ▼
[Card shows "78%", confidence chip, label]
```

**The 20-feature vector (fixed order — the contract; same on Kiosk and server):**
```
0  age_years            (questionnaire)      10 ema_energy_avg          (mc_ema)
1  gender_code          (questionnaire)      11 ema_sleep_avg           (mc_ema)
2  handedness_code      (questionnaire)      12 ema_completion_rate     (mc_ema)
3  trauma_flag          (questionnaire)      13 journal_entry_count     (mc_journal)
4  phq9_total           (session result)     14 journal_negative_ratio  (mc_journal)
5  gad7_total           (session result)     15 journal_positive_ratio  (mc_journal)
6  mmse_total           (session result)     16 games_session_count     (mc_games)
7  days_since_v1        (computed on Kiosk)   17 games_attention_accuracy(mc_games)
8  ema_mood_avg         (mc_ema)             18 games_memory_span       (mc_games)
9  ema_distress_avg     (mc_ema)             19 games_reaction_time_sec (mc_games)
```

---

## 3c. How it handles MISSING / irregular MindCheck data (important!)

Patients WILL skip days or skip whole features. The feature builder never crashes and
never needs "complete" data — here's exactly how, per feature type:

- **Counts → just count what exists.** No journal entries → `journal_entry_count = 0`.
  No games → `games_session_count = 0`. Zero is a valid input number.
- **Averages → average only over what's present.**
  `avg = emaCount > 0 ? sum/emaCount : 0.0` — if they did EMA on 2 of 7 days, we average
  those 2; if zero, we return `0.0` (no divide-by-zero).
- **Completion rate → encodes the missingness itself.**
  `ema_completion_rate = emaDays / daysSinceV1` — 6/7 days → 0.86, 1/7 → 0.14. So
  "skipped days" isn't lost — it becomes a signal the model can use.
- **Ratios → guarded.** No emotions logged → ratio `0.0`.
- **Game metrics with different keys / string values → tolerant.**
  `_numOrNull(metrics['accuracy'] ?? metrics['attention_accuracy'])` handles missing
  keys, and coerces a value that arrives as a String vs a number. One malformed doc
  can't break the whole build.

**Net effect:** whatever subset of the week exists, the builder ALWAYS returns exactly
20 numbers with safe defaults for anything absent. A patient who did nothing at home
still gets a prediction — it's just driven mostly by the questionnaire.

---

## 3d. How EEG slots in LATER (future-proof — no redesign)

Everything is keyed by a **`layer` string**. Today the Kiosk uses `"questionnaire+ema"`
(20 features). The server already defines higher layers, e.g.
`"questionnaire+ema+eeg_bandpass"`. When EEG arrives you just:

1. Point the service at the higher layer:
   `FederatedPredictionService(..., layer: 'questionnaire+ema+eeg_bandpass')`.
2. The Kiosk fetches that layer's spec → **more feature names, bigger weightCount**.
   The model **auto-sizes** from `spec.inputDim` — `FederatedMlp.fromWeights` reads the
   input size from the spec and builds a bigger W1 automatically. No model code change.
3. Add an `eegFeatures` block to the feature builder to fill the new slots.
4. **Each layer has its own separate weights on the server** — the EEG model and the
   no-EEG model don't interfere. A clinic without EEG keeps using `questionnaire+ema`;
   one with EEG uses the EEG layer. Both coexist.

So EEG is purely additive: a new layer name + a bigger feature vector + its own weights.
The model, client, and aggregation code are all layer-agnostic.

---

## 4. How the Kiosk talks to the server (data in / prediction out)

The server has 3 endpoints. Base URL example: `http://<server-ip>:8000` (no trailing slash).

### A) Get the feature spec — what features the model expects
```
GET /federated/feature-spec?layer=questionnaire+ema

Response:
{
  "layer": "questionnaire+ema",
  "featureNames": ["age_years","gender_code", ... 20 names ...],
  "featureMean": [ ...20 numbers... ],   // for standardizing inputs
  "featureStd":  [ ...20 numbers... ],
  "weightCount": 45
}
```

### B) Get the current global model (the weights)
```
GET /federated/model?layer=questionnaire+ema

Response:
{ "layer": "questionnaire+ema", "version": 7, "weights": [ ...45 numbers... ] }
```

### C) Send your clinic's trained weights (federated learning)
This is where "only weights go to the server" happens. After training locally:
```
POST /federated/weights
Content-Type: application/json

{
  "clinicId": "clinic_123",
  "layer": "questionnaire+ema",
  "weights": [ ...45 numbers... ],   // your locally-trained weights
  "sampleCount": 20                  // how many patients you trained on
}

Response:
{ "accepted": true, "globalVersion": 8 }
```

**The weights array order** (same everywhere) is:
`[ W1 (input×2, row by row), b1 (2), W2 (2×1), b2 (1) ]` — total `inputDim*2 + 5`.
For 20 features that's 45 numbers. My Dart model already flattens/unflattens in this
order, so you don't have to think about it — just pass the arrays around.

> The **prediction is NOT an API call** — it runs on the tablet using the weights
> from (B). That's on purpose (privacy). The only server calls are: get weights,
> send weights.

---

## 4b. How the Kiosk EXTRACTS the weights and SENDS them (federated training)

This is the "only weights leave" mechanism, concretely. `contributeLocalTraining`:

```dart
final spec   = await client.fetchFeatureSpec(layer);      // input size + normalization
final global = await client.fetchGlobalModel(layer);      // current weights[45]

final model = FederatedMlp.fromWeights(                    // load global model locally
    inputDim: spec.inputDim, weights: global.weights, ...);

final trainedWeights = model.trainLocal(samples, epochs: 50);  // train on THIS clinic's data
await client.uploadWeights(clinicId: clinicId, layer: layer,
    weights: trainedWeights, sampleCount: samples.length);     // send 45 numbers only
```

**How training makes the weights** — one gradient-descent step per patient, on the tablet:
```dart
final p = predict(x);                 // forward pass → probability
final dOut = p - y;                   // error (y = 1 responder, 0 non-responder)
// backprop: nudge W2,b2 from the error, then W1,b1 from the hidden gradients
w2[j] -= lr * gradW2[j];  b2 -= lr * dOut;
w1[i][j] -= lr * dHidden[j] * x[i];  b1[j] -= lr * dHidden[j];
```
The patient rows (`samples`) are used ONLY inside this loop, on the tablet — never sent.

**How the weights are "extracted"** — the model flattens its matrices into one array,
in the exact order the server expects (`toWeights()`):
```dart
List<double> toWeights() {
  final out = <double>[];
  for (final row in w1) { out.add(row[0]); out.add(row[1]); }  // W1 [20×2] row-major
  out.addAll(b1);                                              // b1 [2]
  out.add(w2[0][0]); out.add(w2[1][0]);                        // W2 [2×1]
  out.addAll(b2);                                              // b2 [1]
  return out;                                                  // length = 45
}
```

**What the server does with them** (verified working) — a running sqrt-weighted average
(a clinic with more patients counts more, but not linearly, so a big clinic can't drown
out small ones):
```
new_global = (old_global * total_weight + incoming * sqrt(sampleCount))
             / (total_weight + sqrt(sampleCount))
```
Then the next Kiosk `GET /federated/model` pulls this improved model down.

**When to call which:**
| Trigger | Call |
|---|---|
| App start / once a day | `fetchGlobalModel` to refresh local weights |
| Doctor taps "Generate" at a visit | `predictForParticipant` (on-device, no upload) |
| A batch of patients get known outcomes | `contributeLocalTraining` (train + upload weights) |

---

## 5. How to use it in your code (copy-paste)

### To show a prediction (this is already wired into the Prediction tab)
```dart
final service = FederatedPredictionService(
  client: FederatedClient(baseUrl: 'http://<server-ip>:8000'),
  featureBuilder: MindcheckFeatureBuilder(),
);

final result = await service.predictForParticipant(
  participantId: participant.id,          // = phone digits
  daysSinceV1: daysSinceFirstVisit,       // int
  questionnaire: QuestionnaireFeatures(
    ageYears: participant.age?.toDouble() ?? 0,
    genderCode: participant.gender == 'M' ? 1 : 0,
    handednessCode: 1,   // 1 = right
    traumaFlag: 0,       // 1/0
    phq9Total: phq9,     // <-- from the session results
    gad7Total: gad7,     // <-- from the session results
    mmseTotal: mmse,     // <-- from the session results
  ),
);

// Feed the dashboard:
result.percent;                 // e.g. 78  ->  "78%"
result.confidenceLevel;         // "low" | "medium" | "high"
result.probabilityOfResponse;   // 0.0..1.0
result.layerUsed;               // "questionnaire+ema"
result.modelVersion;            // which global model was used
```

### To contribute to federated learning (background, when you have outcomes)
```dart
await service.contributeLocalTraining(
  clinicId: clientId,
  samples: [ (featureVector, label0or1), ... ],  // data stays on the tablet
);
```

---

## 6. Quick summary — what I added vs what YOU add

**What I added (done on this branch):**
- The on-device model (`FederatedMlp`) — predict + train.
- The server client (`FederatedClient`) — the 3 HTTP calls.
- The feature builder (`MindcheckFeatureBuilder`) — reads `mc_*`, handles missing data.
- The orchestrator (`FederatedPredictionService`) — one call does everything.
- The dashboard **Prediction tab** + card that shows the % + confidence.

**What YOU add (to make it fully live):**

*Must-do (small, marked `TODO(kaustubh)`):*
1. **Feed real questionnaire scores.** In `physician_dashboard_screen.dart`, the
   `FederatedPredictionCard` gets PHQ-9/GAD-7/MMSE = 0. Pass the real totals from the
   participant's latest session results.
2. **Set the server address.** Change `kFederatedServerBaseUrl` from
   `http://127.0.0.1:8000` to the real running server.

*To enable federated LEARNING (when you have patient outcomes):*
3. Call `service.contributeLocalTraining(clinicId, samples)` — e.g. a weekly job, or
   a button on the admin dashboard. `samples` = `[(featureVector, label 0/1), …]`
   built from patients whose response outcome is known. This trains locally and
   uploads only weights. (Prediction already works without this.)

*Housekeeping:*
4. `flutter pub get` in `kiosk_data` (pulls `http`), then `flutter analyze`.
5. Merge the MindCheck `mc_*` Firestore rules into the shared project's rules
   (see section 2) so the patient can write their data.

---

## 6b. The whole thing in one picture

```
PHONE                 FIREBASE                 KIOSK (tablet)              SERVER
─────                 ────────                 ─────────────              ──────
MindCheck ──EMA/────► participants/{id}/mc_* ──read──► feature builder
          journal/                                       │ (missing data → safe
          games                                          │  defaults; gaps become
                                                         │  completion_rate)
                                                         ▼
                                            FederatedMlp (on device)
                                             ├─ predict ──► "78%" ──► dashboard
                                             └─ trainLocal ─► weights[45]
                                                                 │
                                                   POST /federated/weights ─► aggregate
                                                   GET  /federated/model   ◄─ global model
```

**In one line:** MindCheck fills Firebase with whatever the patient does; the Kiosk
reads it, tolerates any gaps, runs the model on-device for the prediction, and for
learning it flattens the trained model into 45 numbers and POSTs only those to the
server — which averages every clinic's numbers into one shared model. EEG later is
just a bigger `layer` with its own weights, slotted in without changing this machinery.

---

## 7. What I tested vs what you need to test

**I could not run Flutter here** (it's not installed on my machine), so I could NOT
compile the Kiosk app. What I DID test, with an identical Python copy of the model:

- ✅ The model math is correct (training reduces error; weights round-trip; 45-weight
  layout matches the server).
- ✅ The full server loop works over real HTTP: get spec → get model → 2 clinics train
  + upload weights → server averages → download global → predict. All good.

**Please do on your side:**
1. `cd packages/kiosk_data && flutter pub get` (pulls the `http` package)
2. `flutter analyze` on the changed files (catch any compile issue — I couldn't)
3. Finish the 2 TODOs in section 6
4. Run the physician_web app → select a participant → **Prediction** tab → Generate
5. Confirm login → read MindCheck data → prediction shows.

---

## 8. Files I changed (all on `abhishek` only)

```
NEW  packages/kiosk_core/lib/src/ml/federated_mlp.dart
NEW  packages/kiosk_data/lib/src/federated/federated_client.dart
NEW  packages/kiosk_data/lib/src/federated/mindcheck_feature_builder.dart
NEW  packages/kiosk_data/lib/src/federated/federated_prediction_service.dart
NEW  apps/physician_web/lib/widgets/federated_prediction_card.dart
EDIT packages/kiosk_core/lib/kiosk_core.dart          (export the model)
EDIT packages/kiosk_data/lib/kiosk_data.dart          (export the federated files)
EDIT packages/kiosk_data/pubspec.yaml                 (add http)
EDIT apps/physician_web/lib/screens/physician_dashboard_screen.dart  (Prediction tab)
```

Nothing committed, nothing pushed, your branches untouched. Pull the branch, run
`flutter analyze`, finish the 2 TODOs, and it should light up. Ping me if anything
in the model/server side needs changing — that part's mine.

— Abhishek
