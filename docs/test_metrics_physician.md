---
title: "MindCheck Test Results Reference"
subtitle: "Guide for clinicians"
date: "June 2026"
---

# Overview

This guide describes the metrics shown in the **MindCheck physician dashboard** after a participant completes tests on the kiosk. Each completed test produces a summary score (and, for questionnaires, per-item detail) that you can review when viewing a session.

**How to read metric names.** Dashboard labels combine the test identifier and the field name, for example `phq9_totalScore` or `gonogo_inhibitionScore`. Questionnaire items appear as `phq9_item_3_value` (scored response) and `phq9_item_3_responseTimeMs` (time on that question).

**Timing.** Durations and reaction times are in **milliseconds** (ms) unless noted otherwise. Total duration includes the time from when the participant started the test through submission.

**Skipped tests.** If a participant chooses **Exit test** during a task, no results are saved for that test.

**Visibility.** Your administrator may hide specific metrics from your dashboard view. If a metric listed here does not appear for your account, contact your clinic administrator.

---

## Questionnaire metrics (general pattern)

Most questionnaires report:

| Dashboard label pattern | Meaning |
|-------------------------|---------|
| `{testId}_totalScore` | Sum or computed score from all answered items |
| `{testId}_severityBand` | Clinical severity band (when applicable) |
| `{testId}_totalDurationMs` | Total time from first question to submit |
| `{testId}_item_{n}_value` | Scored response for question *n* |
| `{testId}_item_{n}_responseTimeMs` | Time on question *n* before answering |

For AUDIT, items 2 and 3 may be auto-skipped when question 1 is “Never”; skipped items are scored as 0.

---

## Questionnaires

### GHQ-12

| Metric | Description |
|--------|-------------|
| `ghq12_totalScore` | **Case score** (0–12). Bimodal GHQ scoring: positively worded items (1, 3, 4, 7, 8, 12) score 1 when answer ≤ 1; negatively worded items score 1 when answer ≥ 2. |
| `ghq12_likertTotalScore` | **Likert distress sum** (0–36). Reverse-scored on positive items; direct sum on negative items. |
| `ghq12_severityBand` | `normal` (case score ≤ 3) or `elevated_distress` (≥ 4). |
| `ghq12_totalDurationMs` | Total questionnaire duration. |
| `ghq12_item_{1–12}_value` | Raw Likert selection 0–3 (Not at all → Much more than usual). |
| `ghq12_item_{1–12}_responseTimeMs` | Per-item response time. |

### GHQ-28

| Metric | Description |
|--------|-------------|
| `ghq28_totalScore` | Sum of all 28 item values (0–3 each; range 0–84). |
| `ghq28_severityBand` | `normal` (≤ 23), `mild` (24–47), `moderate` (48–71), `severe` (≥ 72). |
| `ghq28_totalDurationMs` | Total questionnaire duration. |
| `ghq28_item_{1–28}_value` | Item score 0–3. |
| `ghq28_item_{1–28}_responseTimeMs` | Per-item response time. |

### PHQ-9

| Metric | Description |
|--------|-------------|
| `phq9_totalScore` | Sum of 9 items (0–3 each; range 0–27). |
| `phq9_severityBand` | `minimal` (0–4), `mild` (5–9), `moderate` (10–14), `moderately_severe` (15–19), `severe` (20–27). |
| `phq9_totalDurationMs` | Total questionnaire duration. |
| `phq9_item_{1–9}_value` | 0 = Not at all, 1 = Several days, 2 = More than half the days, 3 = Nearly every day. |
| `phq9_item_{1–9}_responseTimeMs` | Per-item response time. |

### GAD-7

| Metric | Description |
|--------|-------------|
| `gad7_totalScore` | Sum of 7 items (0–3 each; range 0–21). |
| `gad7_severityBand` | `minimal` (0–4), `mild` (5–9), `moderate` (10–14), `severe` (15–21). |
| `gad7_totalDurationMs` | Total questionnaire duration. |
| `gad7_item_{1–7}_value` | Same 4-point Likert as PHQ-9. |
| `gad7_item_{1–7}_responseTimeMs` | Per-item response time. |

### Perceived Stress Scale (PSS)

| Metric | Description |
|--------|-------------|
| `pss_totalScore` | Sum after reverse-scoring items 4, 5, 7, and 8; range 0–40. |
| `pss_severityBand` | `low` (0–13), `moderate` (14–26), `high` (27–40). |
| `pss_totalDurationMs` | Total questionnaire duration. |
| `pss_item_{1–10}_value` | 0 = Never … 4 = Very often. |
| `pss_item_{1–10}_responseTimeMs` | Per-item response time. |

### Rosenberg Self-Esteem Scale (RSES)

| Metric | Description |
|--------|-------------|
| `rses_totalScore` | Sum with reverse scoring on items 3, 5, 8, 9, 10; range 0–30. |
| `rses_totalDurationMs` | Total questionnaire duration. |
| `rses_item_{1–10}_value` | 0–3 Likert (strongly agree → strongly disagree). |
| `rses_item_{1–10}_responseTimeMs` | Per-item response time. |

### K10

| Metric | Description |
|--------|-------------|
| `k10_totalScore` | Sum of 10 items (1–5 each; range 10–50). |
| `k10_severityBand` | `low` (10–19), `mild` (20–24), `moderate` (25–29), `severe` (30–50). |
| `k10_totalDurationMs` | Total questionnaire duration. |
| `k10_item_{1–10}_value` | Frequency scale 1–5. |
| `k10_item_{1–10}_responseTimeMs` | Per-item response time. |

### DASS-21

| Metric | Description |
|--------|-------------|
| `dass21_totalScore` | Sum of depression + anxiety + stress subscale scores (each 0–42). |
| `dass21_depressionScore` | 7 depression items, summed and **×2** (range 0–42). |
| `dass21_anxietyScore` | 7 anxiety items, summed and **×2** (range 0–42). |
| `dass21_stressScore` | 7 stress items, summed and **×2** (range 0–42). |
| `dass21_depressionSeverity` | `normal`, `mild`, `moderate`, `severe`, or `extremely_severe` (standard DASS-21 cutoffs). |
| `dass21_anxietySeverity` | Same band labels for anxiety subscale. |
| `dass21_stressSeverity` | Same band labels for stress subscale. |
| `dass21_totalDurationMs` | Total questionnaire duration. |
| `dass21_item_{1–21}_value` | 0–3 severity Likert per item. |
| `dass21_item_{1–21}_responseTimeMs` | Per-item response time. |

### AUDIT — Alcohol Use Disorders Identification Test

| Metric | Description |
|--------|-------------|
| `audit_totalScore` | Sum of scored items (range 0–40). Items 1–8 use frequency scores 0–4; items 9–10 use concern scores 0, 2, or 4. |
| `audit_severityBand` | `low_risk` (0–7), `hazardous` (8–15), `harmful` (16–19), `dependence` (20–40). |
| `audit_totalDurationMs` | Total questionnaire duration. |
| `audit_item_{1–10}_value` | Scored value after scale mapping. |
| `audit_item_{1–10}_responseTimeMs` | Per-item response time; 0 if skipped. |

**Note:** If Q1 is “Never” (score 0), Q2 and Q3 are auto-skipped and scored as 0.

### DAST-10 — Drug Abuse Screening Test

| Metric | Description |
|--------|-------------|
| `dast10_totalScore` | Count of positive screens using DAST-10 scoring rules. Range 0–10. |
| `dast10_severityBand` | `none` (0), `low` (1–2), `moderate` (3–5), `substantial` (6–8), `severe` (9–10). |
| `dast10_totalDurationMs` | Total questionnaire duration. |
| `dast10_item_{1–10}_value` | 0 = No, 1 = Yes (before scoring rules applied). |
| `dast10_item_{1–10}_responseTimeMs` | Per-item response time. |

### SRQ-20

| Metric | Description |
|--------|-------------|
| `srq20_totalScore` | Count of “Yes” answers (0–20). |
| `srq20_severityBand` | `below_cutoff` (< 8) or `probable_case` (≥ 8). |
| `srq20_totalDurationMs` | Total questionnaire duration. |
| `srq20_item_{1–20}_value` | 0 = No, 1 = Yes. |
| `srq20_item_{1–20}_responseTimeMs` | Per-item response time. |

### CAGE-AID

| Metric | Description |
|--------|-------------|
| `cageaid_totalScore` | Count of “Yes” answers (0–4). |
| `cageaid_severityBand` | `negative_screen` (< 2) or `positive_screen` (≥ 2). |
| `cageaid_totalDurationMs` | Total questionnaire duration. |
| `cageaid_item_{1–4}_value` | 0 = No, 1 = Yes. |
| `cageaid_item_{1–4}_responseTimeMs` | Per-item response time. |

---

## Cognitive tasks

### Focus Game — Go/No-Go

20 trials (~80% “go”, ~20% “no-go”). Yellow circle = tap; black square = do not tap.

| Metric | Description |
|--------|-------------|
| `gonogo_totalTrials` | Always 20. |
| `gonogo_hits` | Go trials where the participant tapped. |
| `gonogo_misses` | Go trials with no tap before stimulus ended. |
| `gonogo_falseAlarms` | No-go trials where the participant tapped. |
| `gonogo_correctRejections` | No-go trials with no tap. |
| `gonogo_averageReactionTime` | Mean reaction time (ms) on go trials where the participant tapped. |
| `gonogo_inhibitionScore` | Percentage of no-go trials correctly rejected (0–100). |
| `gonogo_totalDurationMs` | Total game duration including instructions. |

### Spatial Span

Corsi-style task: watch flashing squares, then tap the same sequence. Sequence length increases after success; two failures at a length end the game.

| Metric | Description |
|--------|-------------|
| `attention_totalTrials` | Number of sequence attempts completed. |
| `attention_correctSequences` | Trials where the full sequence was reproduced correctly. |
| `attention_longestSequence` | Longest sequence length achieved. |
| `attention_averageSpan` | Same as longest sequence reached. |
| `attention_accuracy` | Correct sequences ÷ total trials × 100. |
| `attention_averageReactionTime` | Mean time (ms) to complete correct sequences. |
| `attention_totalDurationMs` | Total game duration. |

### Digit Span (forward)

Digits 1–9 shown sequentially; participant recalls in **the same order**. Starts at length 3; increases on success; two failures at a length end the game.

| Metric | Description |
|--------|-------------|
| `memory_totalTrials` | Recall attempts (including retries at the same length). |
| `memory_correctRecalls` | Trials answered correctly. |
| `memory_longestSpan` | Longest sequence length achieved. |
| `memory_averageDigitSpan` | Same value as longest span achieved. |
| `memory_averageReactionTime` | Mean time (ms) from recall prompt to submit on each trial. |
| `memory_accuracy` | Correct recalls ÷ total trials × 100. |
| `memory_totalDurationMs` | Total game duration. |

### Digit Span Backward

Same presentation as forward span, but participant enters digits in **reverse order**. Starts at length 2.

| Metric | Description |
|--------|-------------|
| `digitspanback_totalTrials` | Recall attempts. |
| `digitspanback_correctRecalls` | Trials answered correctly (reverse order). |
| `digitspanback_longestSpan` | Longest sequence length achieved. |
| `digitspanback_averageDigitSpan` | Same as longest span. |
| `digitspanback_averageReactionTime` | Mean recall submit time (ms). |
| `digitspanback_accuracy` | Correct recalls ÷ total trials × 100. |
| `digitspanback_totalDurationMs` | Total game duration. |

### Counting Game — serial 7s

Five steps: subtract 7 from a random starting number (50–999), enter each result.

| Metric | Description |
|--------|-------------|
| `counting_totalSteps` | Always 5. |
| `counting_correctSteps` | Steps with the correct answer. |
| `counting_incorrectSteps` | Steps with a wrong answer. |
| `counting_averageReactionTime` | Mean time (ms) per step. |
| `counting_accuracy` | Correct steps ÷ total steps × 100. |
| `counting_totalTime` | Elapsed seconds for the counting phase. |
| `counting_totalDurationMs` | Total game duration (includes instructions). |

### Middle Fish

Flanker-style task: indicate direction of the **center** fish (20 task trials after practice). Practice must reach ≥ 50% accuracy to continue.

| Metric | Description |
|--------|-------------|
| `middlefish_totalTrials` | Task trials completed (up to 20). |
| `middlefish_correctTrials` | Correct left/right responses. |
| `middlefish_accuracy` | Overall accuracy percentage on task trials. |
| `middlefish_averageReactionTime` | Mean response time (ms). |
| `middlefish_congruentAccuracy` | Accuracy when flankers match the target direction. |
| `middlefish_incongruentAccuracy` | Accuracy when flankers conflict with the target. |
| `middlefish_practiceAttempts` | Number of practice blocks run before passing or finishing. |
| `middlefish_totalDurationMs` | Total game duration. |

### Two Tap

2-minute block: tap once after every two breaths. Focus score reflects timing consistency.

| Metric | Description |
|--------|-------------|
| `twotap_totalBlocks` | Always 1. |
| `twotap_focusScore` | Percentage of inter-tap intervals within ±33% of the participant’s mean interval (0–100). |
| `twotap_totalTaps` | Total taps recorded in the block. |
| `twotap_averageReactionTime` | Mean inter-tap interval (ms). |
| `twotap_totalDurationMs` | Total game duration. |

### Lucky Treasure

Risky choice task: 2 blocks × 20 trials. Choose between two chests with fixed zero-expected-value reward schedules. Block 2 uses different payoff magnitudes (+20/−60 vs +70/−30 in block 1).

| Metric | Description |
|--------|-------------|
| `luckydoor_totalTrials` | Always 40 (2 × 20). |
| `luckydoor_totalCoins` | Running coin total at end (can be negative). |
| `luckydoor_rareLossChoices` | Times the participant chose the “rare loss” door type. |
| `luckydoor_rareGainChoices` | Times the participant chose the “rare gain” door type. |
| `luckydoor_rewardSetId` | Schedule ID (1–8) used in block 1. |
| `luckydoor_block2RewardSetId` | Schedule ID (101–108) used in block 2. |
| `luckydoor_totalDurationMs` | Total game duration. |

**Clinical note:** Higher `rareLossChoices` relative to `rareGainChoices` may indicate risk-seeking preference given the task’s payoff structure. Interpretation should follow your study protocol and published norms for similar paradigms.

---

## Quick reference: test names

| ID (in dashboard) | Test name |
|-------------------|-----------|
| `ghq12` | GHQ-12 |
| `ghq28` | GHQ-28 |
| `phq9` | PHQ-9 |
| `gad7` | GAD-7 |
| `pss` | Perceived Stress Scale |
| `rses` | Rosenberg Self-Esteem Scale |
| `k10` | K10 |
| `dass21` | DASS-21 |
| `audit` | AUDIT |
| `dast10` | DAST-10 |
| `srq20` | SRQ-20 |
| `cageaid` | CAGE-AID |
| `gonogo` | Focus Game (Go/No-Go) |
| `attention` | Spatial Span |
| `memory` | Digit Span |
| `digitspanback` | Digit Span Backward |
| `counting` | Counting Game |
| `middlefish` | Middle Fish |
| `twotap` | Two Tap |
| `luckydoor` | Lucky Treasure |

---

*This document is for clinical reference when reviewing MindCheck session results. Scoring rules follow standard published instruments where applicable; cognitive task metrics are study-specific performance measures.*
