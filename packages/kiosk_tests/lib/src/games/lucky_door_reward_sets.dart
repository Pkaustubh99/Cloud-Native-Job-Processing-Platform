import 'dart:math';

/// Fixed 20-trial outcome schedule for one Lucky Treasure block.
///
/// Each door type uses a predetermined sequence (14 common + 6 rare outcomes)
/// matching the block's payoff profile.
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

/// Payoff profile for a Lucky Treasure block (70% common / 30% rare).
class LuckyDoorRewardProfile {
  const LuckyDoorRewardProfile({
    required this.rareLossCommon,
    required this.rareLossRare,
    required this.rareGainCommon,
    required this.rareGainRare,
    required this.commonCount,
    required this.rareCount,
  });

  final int rareLossCommon;
  final int rareLossRare;
  final int rareGainCommon;
  final int rareGainRare;
  final int commonCount;
  final int rareCount;
}

/// Block 1: +30 (70%) / −70 (30%) rare loss; −30 (70%) / +70 (30%) rare gain.
const luckyDoorBlock1Profile = LuckyDoorRewardProfile(
  rareLossCommon: 30,
  rareLossRare: -70,
  rareGainCommon: -30,
  rareGainRare: 70,
  commonCount: 14,
  rareCount: 6,
);

/// Block 2: +20 (70%) / −60 (30%) rare loss; −20 (70%) / +60 (30%) rare gain.
const luckyDoorBlock2Profile = LuckyDoorRewardProfile(
  rareLossCommon: 20,
  rareLossRare: -60,
  rareGainCommon: -20,
  rareGainRare: 60,
  commonCount: 14,
  rareCount: 6,
);

/// Eight premade block-1 schedules (generated with fixed seeds 1–8).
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

/// Eight premade block-2 schedules (seeds 101–108).
final luckyDoorBlock2RewardSets = List<LuckyDoorRewardSet>.generate(
  8,
  (index) => generateLuckyDoorRewardSet(
    id: 101 + index,
    profile: luckyDoorBlock2Profile,
    seed: 101 + index,
  ),
);

LuckyDoorRewardSet generateLuckyDoorRewardSet({
  required int id,
  required LuckyDoorRewardProfile profile,
  required int seed,
}) {
  final rng = Random(seed);
  final rareLoss = <int>[
    ...List.filled(profile.commonCount, profile.rareLossCommon),
    ...List.filled(profile.rareCount, profile.rareLossRare),
  ]..shuffle(rng);
  final rareGain = <int>[
    ...List.filled(profile.commonCount, profile.rareGainCommon),
    ...List.filled(profile.rareCount, profile.rareGainRare),
  ]..shuffle(rng);
  return LuckyDoorRewardSet(
    id: id,
    rareLossOutcomes: rareLoss,
    rareGainOutcomes: rareGain,
  );
}

/// Validates a premade reward schedule against [profile].
bool isValidLuckyDoorRewardSet(
  LuckyDoorRewardSet set,
  LuckyDoorRewardProfile profile,
) {
  if (set.rareLossOutcomes.length != luckyDoorTrialsPerBlock) return false;
  if (set.rareGainOutcomes.length != luckyDoorTrialsPerBlock) return false;
  if (!_isValidRareLossSequence(set.rareLossOutcomes, profile)) return false;
  if (!_isValidRareGainSequence(set.rareGainOutcomes, profile)) return false;
  return true;
}

bool _isValidRareLossSequence(
  List<int> outcomes,
  LuckyDoorRewardProfile profile,
) {
  return outcomes.where((value) => value == profile.rareLossCommon).length ==
          profile.commonCount &&
      outcomes.where((value) => value == profile.rareLossRare).length ==
          profile.rareCount;
}

bool _isValidRareGainSequence(
  List<int> outcomes,
  LuckyDoorRewardProfile profile,
) {
  return outcomes.where((value) => value == profile.rareGainCommon).length ==
          profile.commonCount &&
      outcomes.where((value) => value == profile.rareGainRare).length ==
          profile.rareCount;
}
