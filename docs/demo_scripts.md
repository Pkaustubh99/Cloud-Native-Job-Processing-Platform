# Cognitive Kiosk — Demo video scripts

Scripts for team demos at IIT Kanpur / CMHW. Language is kept plain so counselors, administrators, and non-specialists can follow.

**Suggested recording order**
1. Main platform demo (this document, Parts 1–6) — ~25–35 min with edits
2. One short video per cognitive game (Game scripts below) — ~3–5 min each

**On-screen cues** are in `[brackets]`. **Narration** is the spoken script.

---

## Part 1 — Introduction: what the Cognitive Kiosk is (~5–7 min)

### Opening

`[Slide 1 — title slide, or kiosk hardware + warm UI montage]`

**Narration**

> Today we’re walking through the **Cognitive Kiosk** — a tablet-based assessment platform built at IIT Kanpur as part of the TRANSiT Lab and Neuroclinical Innovative Solutions ecosystem.
>
> In simple terms: it lets someone complete short questionnaires and small interactive tasks on their own, while a counselor reviews structured results afterward — without needing a specialist to administer every question by hand.

`[Cut to Slide 2 — “Why this matters”]`

**Narration**

> Mental health care in India faces a familiar gap: there are far too few psychiatrists per lakh of population, many people wait months before getting effective help, and a large share do not improve on their first treatment try.
>
> What the kiosk adds is **objective, repeatable measurement** — not instead of a conversation, but alongside it. It can flag problems earlier, help counselors see patterns across many students, and eventually support better triage and follow-up. Identifying similar patterns across groups can help councellors figure out structural issues in the institute.

`[Slide 3 — six domains; highlight tasks you actually ship today]`

**Narration**

> The full research vision covers six areas: attention and self-control, decision-making under risk, awareness of bodily signals, social understanding, symptom questionnaires, and substance-use screening.
>
> **What you’ll see in this demo** is the operational kiosk software: validated symptom scales like PHQ-9 and GAD-7, plus eight cognitive games — Go/No-Go, Spatial Span, Digit Span forward and backward, serial 7s counting, Middle Fish, Two Tap, and Lucky Treasure.
>
> A student can work through a configured set in roughly 30–45 minutes, depending on what the counselor enables.

`[Brief montage: instruction screens → game UI → metrics table in physician dashboard]`

**Narration**

> Everything is designed for **self-administration**: clear instructions, large touch targets, English or Hindi, and results that land automatically in the counselor’s dashboard.

---

## Part 2 — User story: CMHW at IIT Kanpur (~4–5 min)

`[Simple diagram or whiteboard animation: CMHW → Counselors → Students → Kiosk]`

**Narration**

> Let me ground this in how we expect it to work **here on campus**.
>
> **CMHW** — the Center for Mental Health and Wellbeing — is our **client organization**. They own the deployment and define how counseling services use the tool.
>
> **Counselors under CMHW** are our **clinicians** in the system. Each counselor has a login for the physician web dashboard and for the Android kiosk.
>
> **Students** are **participants**. They do not need accounts. They only enter a short participant ID at the kiosk — often a study code or appointment reference the counselor gives them.

### A typical session (walk through as a story)

`[Optional: simple 4-step graphic]`

**Narration**

> **Before the student arrives**, a counselor opens the physician dashboard and chooses which tests belong in today’s session — for example PHQ-9, GAD-7, and two cognitive games. CMHW can also define **test buckets** (presets like “First visit screening” or “4-week follow-up”) so counselors apply a standard package in one click.
>
> **When the student sits at the kiosk**, the counselor logs in on the tablet, selects English or Hindi, enters the participant ID, and hands the device over. The student completes tasks privately.
>
> **During or after the session**, the counselor opens the same participant on the web dashboard, picks that session, and reviews scores — total symptom severity, game accuracy, reaction times, and so on.
>
> **In the counseling conversation**, those numbers support the discussion: “Your anxiety score went down since last month,” or “Reaction time improved but digit memory is still low — let’s talk about sleep and concentration.”

`[Emphasize privacy note on screen]`

**Narration**

> Important: the kiosk is a **measurement aid**, not a diagnosis machine. Counselors keep clinical judgment; the kiosk supplies consistent data they can trust across visits.

---

## Part 3 — High-level platform overview (~3–4 min)

`[Three-panel graphic: Admin web | Physician web | Android kiosk]`

**Narration**

> The platform has three faces:
>
> **1. Admin web** — for CMHW administrators or lab staff. Create the CMHW client, register counselor accounts, define test buckets, and view participants across the organization.
>
> **2. Physician web** — for counselors day to day. Configure which tests run on the kiosk, then review each student’s session results in a metrics table.
>
> **3. Android kiosk app** — what the student touches. Language selection, participant ID, then questionnaires and games one after another.
>
> All three connect to the same secure cloud backend. When a student finishes a task, results are available to that counselor within seconds.

`[Show architecture simply: Tablet → Cloud → Counselor laptop]`

**Narration**

> There is no USB export or manual scoring. Configure once, run on the tablet, review on the web.

`[Teaser clip — 5 seconds each from 2–3 games]`

**Narration**

> We’ll also publish **separate short demos for each game** — what it measures in everyday language, which numbers the dashboard shows, and a full playthrough. Those are meant for counselors who want to understand one task at a time.

---

## Part 4 — Interface walkthrough: dashboards step by step (~10–12 min)

### 4A — Admin web

`[Screen record: admin login]`

**Narration**

> I’ll start with the **admin dashboard**, which CMHW’s technical coordinator or our lab uses for setup.

**Step 1 — Login**

> Sign in with an admin account. This role manages organizations, not individual counseling sessions.

`[Clients list]`

**Step 2 — Clients**

> The home screen lists **clients** — organizations using the kiosk. Here we have **CMHW**.

`[Open CMHW client detail — three tabs visible]`

**Step 3 — Client detail: three tabs**

> Inside CMHW we see three tabs:
>
> - **Physicians** — counselor accounts  
> - **Test buckets** — named presets of tests  
> - **Participants** — students who have completed at least one session  

`[Physicians tab → tap a counselor → physician detail]`

**Step 4 — Add / manage counselors**

> Tap **+** to register a counselor: email, display name, temporary password. Each counselor is linked to CMHW.
>
> Opening a counselor shows their profile and which tests they’re allowed to run. Admins can apply a test bucket here so new counselors start with the right package.

`[Test buckets tab → show create + list]`


**Step 5 — Test buckets**

> **Test buckets** let CMHW standardize care pathways. Example buckets:
>
> - *Initial student screening* — PHQ-9, GAD-7, GHQ-12, Go/No-Go  
> - *Follow-up visit* — PHQ-9, GAD-7, Digit Span  
>
> Counselors apply these presets instead of picking twenty checkboxes every time.

`[Participants tab — list only, no sensitive data on screen]`

**Step 6 — Participants (admin view)**

> The participants list is for oversight — how many students have been seen, optional labels, session history. Day-to-day review still happens in the physician dashboard.


---

### 4B — Physician web (counselor dashboard)

`[Screen record: counselor login]`

**Narration**

> Now the **counselor view** — what CMHW staff use after a student visits the kiosk.

**Step 1 — Login**

> The counselor signs in with their own account. The title bar shows their name.

`[Point to tune icon in app bar]`

**Step 2 — Configure session tests**

> Before students arrive, tap the **session tests** icon.
>
> They can **apply a test bucket** from CMHW, or tick individual questionnaires and games.
>
> Tap **Save**. This list is what the Android kiosk will load for their next sessions.

`[Left sidebar: Participants]`

**Step 3 — Participants list**

> The left panel lists **participants**. A student appears here automatically after their first kiosk session.
>
> Select a student to see their **sessions** underneath — Session 1, Session 2, and so on.

`[Select session → main panel]`

**Step 4 — Session results**

> The main area shows the participant ID or label, a **test dropdown**, and a **metrics table**.
>
> Choose PHQ-9 — you see total score, severity band, time taken, and each question’s score.
>
> Switch to Go/No-Go — you see hits, false alarms, inhibition score, average reaction time.

`[Scroll metrics table]`

**Step 5 — Reading the table**

> Each row is one measurement. Names like `phq9_totalScore` mean “PHQ-9 total score.” Counselors don’t need to memorize these — the table shows plain labels.
>
> If a metric is hidden for a counselor, their administrator can toggle visibility per account.

`[Mention: no result if student exited a test]`

**Step 6 — Exit test behavior**

> If a student taps **Exit test** during a task, **nothing is saved** for that task. The counselor will see missing results for that item only.

---

### 4C — Android kiosk app

`[Screen record on tablet]`

**Narration**

> Finally, what the **student experiences** on the Android kiosk.

**Step 1 — Counselor login on tablet**

> The counselor logs in on the kiosk with the same credentials as the web dashboard. Students do not log in.

`[Language selection — English / Hindi]`

**Step 2 — Language**

> Choose **English** or **Hindi**. All instructions and questionnaires follow that language.

`[Participant ID screen — show “Tests for this session: …” line]`

**Step 3 — Participant ID**

> Enter the participant ID — for demo, something like `DEMO-001`.
>
> The screen confirms **which tests** will run, pulled from the counselor’s saved settings.
>
> Tap **Continue**.

`[Questionnaire example — PHQ-9 first question; show back button if enabled]`

**Step 4 — Questionnaires**

> Questionnaires show one question per screen. The student selects an answer and moves forward. They can go **back** to change a previous answer where supported.

`[Game instruction screen → game play]`

**Step 5 — Games**

> Each game starts with a short **instruction screen** — sometimes with a visual demo — then the task itself.
>
> Games run **in sequence** until the configured list is finished.

`[Session complete checkmark]`

**Step 6 — Session complete**

> When everything is done, the student sees **Session complete**. The counselor can start the next student with a new ID.

---

Lets take short look at what all tests are available, what is asks, key dashboard fields, what is the Severity band it measures.

Use this table when walking through PHQ-9 / GAD-7 on the physician dashboard during Part 4.

| Test | What it asks | Key dashboard fields | Severity bands (examples) |
|------|----------------|----------------------|---------------------------|
| PHQ-9 | Depression symptoms (2 weeks) | `phq9_totalScore`, `phq9_severityBand` | minimal → severe |
| GAD-7 | Anxiety symptoms | `gad7_totalScore`, `gad7_severityBand` | minimal → severe |
| DASS-21 | Depression, anxiety, stress subscales | `dass21_depressionScore`, etc. | normal → extremely severe |
| GHQ-12 | General distress | `ghq12_totalScore`, `ghq12_severityBand` | normal / elevated |
| K10 | Psychological distress frequency | `k10_totalScore` | low → severe |
| PSS | Perceived stress | `pss_totalScore` | low / moderate / high |
| AUDIT | Alcohol use | `audit_totalScore` | low risk → dependence |
| DAST-10 | Drug use screen | `dast10_totalScore` | none → severe |
| SRQ-20 | General mental health screen | `srq20_totalScore` | below cutoff / probable case |
| CAGE-AID | Alcohol + drug quick screen | `cageaid_totalScore` | negative / positive screen |

**Counselor framing (one sentence)**

> “These are the same standardized forms used in clinics worldwide — the kiosk automates scoring so you can spend time on the person, not arithmetic.”

## Part 5 — Concluding remarks (~2–3 min)

`[Return to Slide 7 or 10 — traction / partners; CMHW logo if available]`

**Narration**

> To close: the Cognitive Kiosk is **already running** at IIT Kanpur — hardware, software, and clinical partnerships are in place. CMHW is a natural home for this because counseling here already serves a large student community that needs scalable, dignified screening.

`[Slide 9 — roadmap graphic, keep brief]`

**Narration**

> The research program will grow — larger normative datasets, follow-up across treatment cycles, and integration with biomarker work in PRISM. Those are **next chapters**.
>
> What matters for CMHW **today** is concrete: a counselor can configure a session in under a minute, a student can complete standardized measures without staff reading every question aloud, and results appear in one place for the next conversation.

### How it fits counseling workflows

`[Bullet list on screen — keep to 3 items]`

**Narration**

> **First visits** — symptom scales plus one or two short games establish a baseline before deep clinical work.
>
> **Follow-ups** — repeat the same bucket every 4–6 weeks to see whether scores move with counseling, referrals, or lifestyle changes.
>
> **Triage** — when demand is high, structured scores help decide who needs urgent attention versus watchful waiting — always alongside clinical judgment.

`[Slide 11 — closing slide]`

**Narration**

> We’re excited to pilot this with CMHW counselors and the student community. The separate game videos go deeper on each task; this demo showed how the pieces connect.
>
> Thank you — happy to take questions.

---

# Separate game demo scripts

Each game video follows the same structure:
1. **What it is** (15–20 sec)  
2. **Why we use it** — research link in plain language (30–45 sec)  
3. **Metrics & how counselors can use them** (45–60 sec)  
4. **Playthrough** (60–120 sec)  
5. **Closing line** (10 sec)

---

## Game 1 — Focus Game (Go/No-Go)

`[Instruction screen: yellow circle / black square]`

**What it is**

> The **Focus Game** is a quick impulse-control task. A yellow circle means **tap as fast as you can**. A black square means **do not tap**. Twenty trials, mostly circles, a few squares.

**Why we use it**

> Many conditions — ADHD, depression, OCD, schizophrenia — affect **stopping yourself** when you should. This game is a standard lab measure of that skill, packaged so anyone can do it on a tablet. Poor inhibition often shows up as tapping when you should hold still.

**Metrics**

| Metric | Plain meaning | Counselor use |
|--------|---------------|---------------|
| `gonogo_hits` | Correct taps on “go” trials | Low hits → inattention or slow responding |
| `gonogo_misses` | Missed “go” trials | High misses → fatigue, disengagement, or slow processing |
| `gonogo_falseAlarms` | Tapped on “don’t tap” trials | **Key marker** — more false alarms → harder to inhibit impulses |
| `gonogo_correctRejections` | Correctly withheld on “don’t tap” | Higher is better self-control |
| `gonogo_inhibitionScore` | % of no-go trials where they did not tap | Single summary of self-control (0–100) |
| `gonogo_averageReactionTime` | Speed on correct go trials (ms) | Very slow → low energy or caution; very fast + many false alarms → impulsive |
| `gonogo_totalDurationMs` | Total task time | Feasibility / engagement |

**Playthrough narration**

> `[Show instruction]` Read the rule aloud once, then start.
>
> `[Yellow circle]` Tap quickly.
>
> `[Black square]` Hands off — this is the hard part.
>
> `[End]` Mention final inhibition score and false alarms in the dashboard.

**Closing**

> Use this when you care about **attention and impulse control** — common in anxiety-driven rushing, ADHD referrals, or monitoring recovery.

---

## Game 2 — Spatial Span

`[Instruction: orange squares flashing in sequence]`

**What it is**

> **Spatial Span** is a “Corsi block” style task. Orange squares flash in a pattern; the student taps the same locations **in order**. Sequences get longer after success; two mistakes at a length end the game.

**Why we use it**

> It measures **visual working memory** — holding a spatial pattern in mind for a few seconds. That skill supports planning, following directions, and everyday tasks like remembering where items were on a desk. It’s sensitive to depression, stress, and early cognitive change.

**Metrics**

| Metric | Plain meaning | Counselor use |
|--------|---------------|---------------|
| `attention_longestSequence` / `attention_averageSpan` | Longest pattern length reached | Main outcome — like “span of 5” vs “span of 7” |
| `attention_correctSequences` | How many patterns were perfect | Effort vs luck |
| `attention_totalTrials` | Attempts before game ended | More trials → engaged longer |
| `attention_accuracy` | % correct | Overall performance |
| `attention_averageReactionTime` | Time to complete correct patterns | Slow → careful or cognitively loaded |
| `attention_totalDurationMs` | Total time | Session pacing |

**Playthrough narration**

> Watch the flashes — don’t tap yet.
>
> Now reproduce the sequence left to right.
>
> Note when length increases and when the game ends after two errors.

**Closing**

> Pair with self-reported concentration problems or follow-up after interventions targeting sleep and stress.

---

## Game 3 — Digit Span (forward)

`[Instruction: numbers appear one by one; numpad entry]`

**What it is**

> **Digit Span** shows digits one at a time. The student re-enters them in the **same order**. Starts at three digits; length increases with success.

**Why we use it**

> This is one of the oldest tests in psychology — **verbal working memory**. It correlates with ability to hold information in mind while thinking. Clinically, low spans appear in depression, anxiety rumination, sleep deprivation, and cognitive disorders.

**Metrics**

| Metric | Plain meaning | Counselor use |
|--------|---------------|---------------|
| `memory_longestSpan` / `memory_averageDigitSpan` | Longest digit length achieved | Primary outcome |
| `memory_correctRecalls` | Correct trials | Consistency |
| `memory_accuracy` | % correct | Quick snapshot |
| `memory_averageReactionTime` | Time to enter answer | Anxiety can speed or slow entry |
| `memory_totalTrials` | Attempt count | Engagement |
| `memory_totalDurationMs` | Total time | — |

**Playthrough narration**

> Show a 3-digit round, successful entry, then a longer round and optional failure.

**Closing**

> Simple, widely understood — good for **repeat visits** because counselors intuitively grasp “they held 4 digits vs 6 digits last month.”

---

## Game 4 — Digit Span Backward

`[Instruction: reverse order emphasis]`

**What it is**

> Same presentation as forward span, but the student enters digits **backwards** — last digit first. Starts at two digits.

**Why we use it**

> Backward span is **harder** because it forces mental manipulation, not just echoing. It’s more sensitive to executive problems — organizing thought, switching strategy — common when stress or mood symptoms affect concentration.

**Metrics**

| Metric | Plain meaning | Counselor use |
|--------|---------------|---------------|
| `digitspanback_longestSpan` | Longest reverse span | Compare to forward span — bigger gap → manipulation difficulty |
| `digitspanback_correctRecalls` | Correct trials | — |
| `digitspanback_accuracy` | % correct | — |
| `digitspanback_averageReactionTime` | Entry time | — |
| `digitspanback_totalTrials` | Attempts | — |

**Playthrough narration**

> Example: see 2 – 8 – 5 → enter 5 – 8 – 2.
>
> Show Clear / Delete / Submit on numpad.

**Closing**

> Use when forward span looks normal but the student reports **mental fog** or trouble planning — backward span often drops first.

---

## Game 5 — Counting Game (serial 7s)

`[Instruction: subtract 7 repeatedly]`

**What it is**

> The **Counting Game** is five steps of **serial sevens**: start from a random number between 50 and 999, subtract 7, enter the answer, repeat.

**Why we use it**

> Doctors have used this in bedside exams for decades as a rough check of **mental arithmetic and sustained attention**. It’s not a full IQ test — but errors and slowness can flag confusion, anxiety overload, or cognitive slowing worth exploring in session.

**Metrics**

| Metric | Plain meaning | Counselor use |
|--------|---------------|---------------|
| `counting_correctSteps` | Right answers (of 5) | 5/5 vs 2/5 is immediately interpretable |
| `counting_incorrectSteps` | Wrong answers | Pattern of errors → discuss fatigue or panic |
| `counting_accuracy` | % correct | Quick summary |
| `counting_averageReactionTime` | Time per step | Rushing vs stuck |
| `counting_totalTime` | Seconds in counting phase | — |
| `counting_totalDurationMs` | Includes instructions | — |

**Playthrough narration**

> Walk through one correct subtraction, show keypad entry, complete or fail one step.

**Closing**

> Very short — good add-on when you want a **familiar clinical probe** without a long game.

---

## Game 6 — Middle Fish (Flanker task)

`[Instruction steps: fixation +, middle fish, tap left/right]`

**What it is**

> **Middle Fish** is an attention game. Fish arrows appear around a central cross; only the **middle fish** matters. Tap left or right for its direction. Flanking fish either match (easy) or conflict (hard). Practice until at least 50% correct, then 20 main trials.

**Why we use it**

> It measures **selective attention** — ignoring distraction. Depression, anxiety, and ADHD often worsen performance when surrounding information conflicts with the target. The gap between “easy” and “hard” trials is especially informative.

**Metrics**

| Metric | Plain meaning | Counselor use |
|--------|---------------|---------------|
| `middlefish_accuracy` | Overall correct % | Global attention |
| `middlefish_congruentAccuracy` | Accuracy when flanking fish agree | Baseline attention |
| `middlefish_incongruentAccuracy` | Accuracy when flanking fish conflict | **Key** — drops here → interference problem |
| `middlefish_averageReactionTime` | Response speed | — |
| `middlefish_practiceAttempts` | Practice blocks needed | High count → learning difficulty or frustration |
| `middlefish_totalTrials` | Main trials completed | — |

**Playthrough narration**

> Show congruent trial (all fish same direction) vs incongruent (middle opposes sides).
>
> Tap left/right on screen edges.

**Closing**

> Explain to students: “This checks how well you focus when things around you are distracting” — relatable for exam stress and rumination.

---

## Game 7 — Two Tap (interoceptive timing)

`[Instruction: eyes closed, tap every two breaths, 2 minutes]`

**What it is**

> **Two Tap** asks the student to **close their eyes**, breathe normally, and **tap once after every two breaths** for about two minutes.

**Why we use it**

> This probes **interoception** — sensing internal body signals like breathing. Many mood and anxiety disorders involve being “out of sync” with bodily rhythms. Consistent tapping after two breaths suggests better body awareness; very irregular timing may warrant exploring stress, dissociation, or anxiety in counseling.

**Metrics**

| Metric | Plain meaning | Counselor use |
|--------|---------------|---------------|
| `twotap_focusScore` | % of tap intervals within ±33% of personal average | **Main score** — higher = steadier body-linked rhythm |
| `twotap_totalTaps` | Number of taps | Too few → disengagement or long breath-holding |
| `twotap_averageReactionTime` | Mean time between taps (ms) | Rough breathing cadence proxy |
| `twotap_totalDurationMs` | Task length | — |

**Playthrough narration**

> Emphasize calm environment, eyes closed, gentle tapping.
>
> Do not rush the full two minutes on video — show 10–15 seconds then cut to dashboard score.

**Closing**

> Unique among the games — best when CMHW wants a **mind–body** angle, not just puzzles on a screen.

---

## Game 8 — Lucky Treasure (risky choice / Lucky Door)

`[Instruction: two chests, gain/lose coins; block transition]`

**What it is**

> **Lucky Treasure** is a decision game: two treasure chests per trial, pick left or right, gain or lose coins. **40 trials** in **two blocks** with different payoff setups. Coin total updates after each choice.

**Why we use it**

> It comes from research on **risk and reward** — how people choose when one option offers a rare big loss and the other a rare big gain. Patterns relate to depression (loss sensitivity), addiction risk, and impulsive decision-making. Not a moral judgment — a behavioral snapshot.

**Metrics**

| Metric | Plain meaning | Counselor use |
|--------|---------------|---------------|
| `luckydoor_totalCoins` | Final coin total | Overall outcome — context-dependent |
| `luckydoor_rareLossChoices` | Picks of the “risky loss” door type | More picks → willingness to accept rare large losses |
| `luckydoor_rareGainChoices` | Picks of the “safe gain” door type | Compare to rare loss choices |
| `luckydoor_totalTrials` | Always 40 | Completeness check |
| `luckydoor_rewardSetId` / `luckydoor_block2RewardSetId` | Internal schedule IDs | For research reproducibility |
| `luckydoor_totalDurationMs` | Total time | — |

**Playthrough narration**

> Show one choice, coin update, then mention block 2 transition screen (“rewards may work differently”).
>
> Avoid over-interpreting a single demo run.

**Closing**

> Most relevant when substance use, impulsivity, or anhedonia are clinical themes — pair with AUDIT/DAST-10 or mood scales.

---

# Appendix A — Questionnaires (for main demo, not separate videos)

Use this table when walking through PHQ-9 / GAD-7 on the physician dashboard during Part 4.

| Test | What it asks | Key dashboard fields | Severity bands (examples) |
|------|----------------|----------------------|---------------------------|
| PHQ-9 | Depression symptoms (2 weeks) | `phq9_totalScore`, `phq9_severityBand` | minimal → severe |
| GAD-7 | Anxiety symptoms | `gad7_totalScore`, `gad7_severityBand` | minimal → severe |
| DASS-21 | Depression, anxiety, stress subscales | `dass21_depressionScore`, etc. | normal → extremely severe |
| GHQ-12 | General distress | `ghq12_totalScore`, `ghq12_severityBand` | normal / elevated |
| K10 | Psychological distress frequency | `k10_totalScore` | low → severe |
| PSS | Perceived stress | `pss_totalScore` | low / moderate / high |
| AUDIT | Alcohol use | `audit_totalScore` | low risk → dependence |
| DAST-10 | Drug use screen | `dast10_totalScore` | none → severe |
| SRQ-20 | General mental health screen | `srq20_totalScore` | below cutoff / probable case |
| CAGE-AID | Alcohol + drug quick screen | `cageaid_totalScore` | negative / positive screen |

**Counselor framing (one sentence)**

> “These are the same standardized forms used in clinics worldwide — the kiosk automates scoring so you can spend time on the person, not arithmetic.”

---

# Appendix B — Recording checklist

### Main demo
- [ ] Slide deck `Cognitive_Kiosk_Customer_Deck_v2.pptx` on second monitor
- [ ] Admin account + CMHW client with demo counselor
- [ ] Physician web logged in as demo counselor with test bucket applied
- [ ] Android kiosk with 2–3 tests enabled (one questionnaire + one game minimum)
- [ ] Demo participant ID e.g. `CMHW-DEMO-01` with at least one completed session for metrics view

### Per-game videos
- [ ] Only that game enabled in session tests (faster recording)
- [ ] Fresh participant ID per take
- [ ] Physician dashboard open in split screen for metrics segment

### Tone reminders
- Say **Cognitive Kiosk**, not MindCheck, for this product
- MindCheck (separate app) may be mentioned only as part of the broader ecosystem slide if needed
- Avoid “deficit” language about students — use “pattern,” “score,” “compared to last visit”

---

*Source material: `Cognitive_Kiosk_Customer_Deck_v2.pptx`, `test_metrics_physician.md`, kiosk app codebase. Update scripts when new tests ship.*
