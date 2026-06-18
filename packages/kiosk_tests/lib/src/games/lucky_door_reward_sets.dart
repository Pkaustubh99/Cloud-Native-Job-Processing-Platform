/// Fixed 20-trial outcome schedule for one Lucky Door session.
///
/// Each door type uses a predetermined sequence (14 small wins + 6 large
/// losses for [rareLossOutcomes], 6 large wins + 14 small losses for
/// [rareGainOutcomes]) so empirical EV is zero across the block.
class LuckyDoorRewardSet {
  const LuckyDoorRewardSet({
    required this.id,
    required this.rareLossOutcomes,
    required this.rareGainOutcomes,
  });

  final int id;
  final List<int> rareLossOutcomes;
  final List<int> rareGainOutcomes;
}

/// Eight premade zero-EV schedules (generated with fixed seeds 1–8).
const luckyDoorRewardSets = <LuckyDoorRewardSet>[
  LuckyDoorRewardSet(
    id: 1,
    rareLossOutcomes: [
      -70, 30, 30, 30, -70, -70, 30, 30, 30, -70, 30, 30, 30, 30, 30, 30, 30,
      -70, -70, 30,
    ],
    rareGainOutcomes: [
      -30, -30, 70, -30, -30, -30, -30, 70, -30, -30, 70, -30, -30, 70, -30,
      70, -30, -30, 70, -30,
    ],
  ),
  LuckyDoorRewardSet(
    id: 2,
    rareLossOutcomes: [
      30, 30, 30, -70, -70, 30, 30, -70, 30, -70, 30, 30, 30, -70, 30, -70,
      30, 30, 30, 30,
    ],
    rareGainOutcomes: [
      -30, -30, -30, 70, -30, -30, -30, 70, -30, 70, 70, 70, 70, -30, -30,
      -30, -30, -30, -30, -30,
    ],
  ),
  LuckyDoorRewardSet(
    id: 3,
    rareLossOutcomes: [
      30, 30, 30, -70, -70, 30, 30, 30, 30, -70, 30, 30, -70, -70, -70, 30,
      30, 30, 30, 30,
    ],
    rareGainOutcomes: [
      70, -30, -30, -30, -30, -30, -30, -30, -30, 70, 70, -30, -30, -30, 70,
      -30, -30, -30, 70, 70,
    ],
  ),
  LuckyDoorRewardSet(
    id: 4,
    rareLossOutcomes: [
      -70, 30, 30, 30, 30, 30, 30, -70, -70, 30, -70, 30, -70, 30, 30, 30,
      -70, 30, 30, 30,
    ],
    rareGainOutcomes: [
      -30, 70, -30, -30, -30, -30, 70, -30, -30, 70, -30, 70, -30, 70, -30,
      -30, -30, -30, 70, -30,
    ],
  ),
  LuckyDoorRewardSet(
    id: 5,
    rareLossOutcomes: [
      30, 30, 30, 30, 30, 30, -70, 30, 30, 30, 30, 30, -70, 30, -70, -70,
      -70, 30, -70, 30,
    ],
    rareGainOutcomes: [
      -30, -30, 70, 70, -30, -30, -30, -30, -30, 70, -30, -30, -30, 70, -30,
      -30, 70, 70, -30, -30,
    ],
  ),
  LuckyDoorRewardSet(
    id: 6,
    rareLossOutcomes: [
      30, -70, 30, -70, -70, 30, 30, 30, 30, 30, 30, -70, 30, 30, 30, 30,
      30, -70, 30, -70,
    ],
    rareGainOutcomes: [
      70, 70, -30, -30, -30, -30, 70, -30, -30, -30, 70, 70, -30, -30, -30,
      70, -30, -30, -30, -30,
    ],
  ),
  LuckyDoorRewardSet(
    id: 7,
    rareLossOutcomes: [
      -70, 30, 30, 30, 30, 30, 30, 30, -70, 30, -70, 30, 30, -70, -70, 30,
      30, -70, 30, 30,
    ],
    rareGainOutcomes: [
      -30, -30, 70, 70, -30, -30, -30, -30, 70, -30, 70, 70, -30, -30, -30,
      -30, -30, 70, -30, -30,
    ],
  ),
  LuckyDoorRewardSet(
    id: 8,
    rareLossOutcomes: [
      30, 30, 30, 30, -70, 30, 30, -70, 30, 30, 30, 30, -70, 30, -70, 30,
      -70, -70, 30, 30,
    ],
    rareGainOutcomes: [
      -30, -30, -30, 70, -30, -30, -30, -30, -30, 70, -30, 70, 70, -30, 70,
      -30, -30, -30, -30, 70,
    ],
  ),
];

const luckyDoorTrialsPerBlock = 20;
const luckyDoorBlockCount = 2;

/// Validates a premade reward schedule.
bool isValidLuckyDoorRewardSet(LuckyDoorRewardSet set) {
  if (set.rareLossOutcomes.length != luckyDoorTrialsPerBlock) return false;
  if (set.rareGainOutcomes.length != luckyDoorTrialsPerBlock) return false;
  if (!_isValidRareLossSequence(set.rareLossOutcomes)) return false;
  if (!_isValidRareGainSequence(set.rareGainOutcomes)) return false;
  return true;
}

bool _isValidRareLossSequence(List<int> outcomes) {
  if (outcomes.fold<int>(0, (sum, value) => sum + value) != 0) return false;
  return outcomes.where((value) => value == 30).length == 14 &&
      outcomes.where((value) => value == -70).length == 6;
}

bool _isValidRareGainSequence(List<int> outcomes) {
  if (outcomes.fold<int>(0, (sum, value) => sum + value) != 0) return false;
  return outcomes.where((value) => value == 70).length == 6 &&
      outcomes.where((value) => value == -30).length == 14;
}
