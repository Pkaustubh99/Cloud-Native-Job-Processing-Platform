/**
 * Seed fake kiosk session results so Visualisations (By date / Trends) can be tested.
 *
 * Usage (from firebase/functions, with ADC / service account):
 *   node scripts/seed_viz_fake_sessions.mjs <participantPhoneDigits>
 *   node scripts/seed_viz_fake_sessions.mjs --any
 *
 * Requires:
 *   gcloud auth application-default login
 *   # or GOOGLE_APPLICATION_CREDENTIALS=/path/to/serviceAccount.json
 *
 * Writes several sessions under the participant's clientId / physicianId with
 * PHQ-9, GAD-7, PSS, RSES, and Spatial Span (attention) scores across dates.
 */
import { initializeApp, applicationDefault } from "firebase-admin/app";
import { getFirestore, Timestamp, FieldValue } from "firebase-admin/firestore";

const arg = process.argv[2];
if (!arg) {
  console.error(
    "Usage:\n  node scripts/seed_viz_fake_sessions.mjs <participantPhone>\n  node scripts/seed_viz_fake_sessions.mjs --any"
  );
  process.exit(1);
}

initializeApp({
  credential: applicationDefault(),
  projectId: "kiosk-d6c2d",
});

const db = getFirestore();

function phq9Band(score) {
  if (score <= 4) return "minimal";
  if (score <= 9) return "mild";
  if (score <= 14) return "moderate";
  if (score <= 19) return "moderately_severe";
  return "severe";
}

function gad7Band(score) {
  if (score <= 4) return "minimal";
  if (score <= 9) return "mild";
  if (score <= 14) return "moderate";
  return "severe";
}

function pssBand(score) {
  if (score <= 13) return "low";
  if (score <= 26) return "moderate";
  return "high";
}

function questionnaireResult(testId, totalScore, severityBand, at) {
  return {
    testId,
    metrics: {
      totalScore,
      totalDurationMs: 120000 + Math.floor(Math.random() * 60000),
      ...(severityBand ? { severityBand } : {}),
      items: [],
    },
    collectedAt: Timestamp.fromDate(at),
  };
}

function attentionResult(longest, accuracy, at) {
  return {
    testId: "attention",
    metrics: {
      longestSequence: longest,
      averageSpan: longest - 0.5,
      accuracy,
      avgReactionTimeMs: 450,
      totalDurationMs: 90000,
    },
    collectedAt: Timestamp.fromDate(at),
  };
}

/** Fake sessions shaped like the Visualisations examples. */
function buildSeedPlan(base = new Date()) {
  // Use fixed calendar-ish offsets relative to "now" so trends have history.
  const d = (daysAgo, hour = 10) => {
    const x = new Date(base);
    x.setDate(x.getDate() - daysAgo);
    x.setHours(hour, 0, 0, 0);
    return x;
  };

  return [
    {
      daysAgo: 60,
      note: "Seed: baseline",
      tests: [
        { id: "phq9", score: 9, band: phq9Band(9) },
        { id: "gad7", score: 6, band: gad7Band(6) },
        { id: "pss", score: 13, band: pssBand(13) },
      ],
    },
    {
      daysAgo: 45,
      note: "Seed: stress only",
      tests: [{ id: "pss", score: 13, band: pssBand(13) }],
    },
    {
      daysAgo: 30,
      note: "Seed: mood elevated",
      tests: [
        { id: "phq9", score: 18, band: phq9Band(18) },
        { id: "attention", longest: 4, accuracy: 72 },
      ],
    },
    {
      daysAgo: 14,
      note: "Seed: self-esteem + anxiety",
      tests: [
        { id: "rses", score: 12, band: null },
        { id: "gad7", score: 11, band: gad7Band(11) },
      ],
    },
    {
      daysAgo: 3,
      note: "Seed: improving",
      tests: [
        { id: "phq9", score: 11, band: phq9Band(11) },
        { id: "gad7", score: 7, band: gad7Band(7) },
        { id: "pss", score: 16, band: pssBand(16) },
        { id: "rses", score: 18, band: null },
        { id: "attention", longest: 5, accuracy: 85 },
      ],
    },
  ].map((s) => ({
    ...s,
    at: d(s.daysAgo),
  }));
}

async function resolveParticipant(phoneOrAny) {
  if (phoneOrAny === "--any") {
    const snap = await db.collection("participants").limit(20).get();
    if (snap.empty) {
      throw new Error("No participants in Firestore.");
    }
    // Prefer one that already has clientId + some registration.
    const doc =
      snap.docs.find((d) => d.data()?.clientId && d.data()?.authUid) ||
      snap.docs[0];
    return { id: doc.id, data: doc.data() };
  }

  const doc = await db.collection("participants").doc(phoneOrAny).get();
  if (!doc.exists) {
    throw new Error(`Participant not found: ${phoneOrAny}`);
  }
  return { id: doc.id, data: doc.data() };
}

async function resolvePhysician(clientId) {
  const byClient = await db
    .collection("physicians")
    .where("clientId", "==", clientId)
    .limit(1)
    .get();
  if (!byClient.empty) {
    return { id: byClient.docs[0].id, data: byClient.docs[0].data() };
  }
  const any = await db.collection("physicians").limit(1).get();
  if (any.empty) {
    throw new Error("No physicians found — cannot attach sessions.");
  }
  return { id: any.docs[0].id, data: any.docs[0].data() };
}

const { id: participantId, data: participant } = await resolveParticipant(arg);
const clientId = participant.clientId;
if (!clientId) {
  console.error("Participant has no clientId:", participantId);
  process.exit(1);
}

const { id: physicianId } = await resolvePhysician(clientId);
const plan = buildSeedPlan();

console.log(
  `Seeding Visualisations data for participant=${participantId} ` +
    `(${participant.name || participant.displayName || "unnamed"}), ` +
    `clientId=${clientId}, physicianId=${physicianId}`
);

const batch = db.batch();
const created = [];

for (const session of plan) {
  const sessionRef = db.collection("sessions").doc();
  const testIds = session.tests.map((t) => t.id);

  batch.set(sessionRef, {
    participantId,
    physicianId,
    clientId,
    testIds,
    locale: "en",
    note: session.note,
    startedAt: Timestamp.fromDate(session.at),
    completedAt: Timestamp.fromDate(
      new Date(session.at.getTime() + 25 * 60 * 1000)
    ),
    seededForViz: true,
    createdAt: FieldValue.serverTimestamp(),
  });

  for (const t of session.tests) {
    const resultRef = sessionRef.collection("results").doc(t.id);
    let payload;
    if (t.id === "attention") {
      payload = attentionResult(t.longest, t.accuracy, session.at);
    } else {
      payload = questionnaireResult(t.id, t.score, t.band, session.at);
    }
    payload.participantId = participantId;
    payload.physicianId = physicianId;
    payload.clientId = clientId;
    batch.set(resultRef, payload);
  }

  created.push({
    sessionId: sessionRef.id,
    at: session.at.toISOString().slice(0, 10),
    tests: testIds,
  });
}

await batch.commit();

console.log(`Wrote ${created.length} sessions:`);
for (const c of created) {
  console.log(`  ${c.at}  ${c.sessionId}  [${c.tests.join(", ")}]`);
}
console.log(
  "\nOpen physician dashboard → select this participant → Visualisations."
);
console.log(`Participant ID (phone): ${participantId}`);
