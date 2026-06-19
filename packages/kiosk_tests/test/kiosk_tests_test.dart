import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_tests/kiosk_tests.dart';
import 'package:kiosk_tests/src/games/lucky_door_reward_sets.dart';
import 'package:kiosk_tests/src/widgets/questionnaire_runner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('registry includes GHQ-12', () {
    expect(TestRegistry.get(TestIds.ghq12)?.isActive, isTrue);
  });

  test('registry includes GHQ-28', () {
    expect(TestRegistry.get(TestIds.ghq28)?.isActive, isTrue);
  });

  test('registry includes MindCheck games', () {
    expect(TestRegistry.get(TestIds.goNoGo)?.isActive, isTrue);
    expect(TestRegistry.get(TestIds.attention)?.isActive, isTrue);
    expect(TestRegistry.get(TestIds.memory)?.isActive, isTrue);
    expect(TestRegistry.get(TestIds.counting)?.isActive, isTrue);
  });

  test('ASRM remains inactive', () {
    expect(TestRegistry.get(TestIds.asrm)?.isActive, isFalse);
  });

  test('PSS and RSES questionnaires are active', () {
    expect(TestRegistry.get(TestIds.pss)?.isActive, isTrue);
    expect(TestRegistry.get(TestIds.rses)?.isActive, isTrue);
  });

  test('K10 questionnaire is active', () {
    expect(TestRegistry.get(TestIds.k10)?.isActive, isTrue);
  });

  test('DASS-21 questionnaire is active', () {
    expect(TestRegistry.get(TestIds.dass21)?.isActive, isTrue);
  });

  test('substance and screening questionnaires are active', () {
    expect(TestRegistry.get(TestIds.audit)?.isActive, isTrue);
    expect(TestRegistry.get(TestIds.dast10)?.isActive, isTrue);
    expect(TestRegistry.get(TestIds.srq20)?.isActive, isTrue);
    expect(TestRegistry.get(TestIds.cageAid)?.isActive, isTrue);
  });

  test('NEAT cognitive games are active', () {
    expect(TestRegistry.get(TestIds.middleFish)?.isActive, isTrue);
    expect(TestRegistry.get(TestIds.twoTap)?.isActive, isTrue);
    expect(TestRegistry.get(TestIds.luckyDoor)?.isActive, isTrue);
    expect(TestRegistry.get(TestIds.digitSpanBack)?.isActive, isTrue);
  });

  test('lucky door reward sets are premade schedules with correct payoffs', () {
    expect(luckyDoorRewardSets.length, greaterThanOrEqualTo(5));
    expect(luckyDoorRewardSets.length, lessThanOrEqualTo(10));
    for (final set in luckyDoorRewardSets) {
      expect(isValidLuckyDoorRewardSet(set, luckyDoorBlock1Profile), isTrue);
    }
    expect(luckyDoorBlock2RewardSets.length, 8);
    for (final set in luckyDoorBlock2RewardSets) {
      expect(isValidLuckyDoorRewardSet(set, luckyDoorBlock2Profile), isTrue);
    }
  });

  test('calculateDast10Score applies reverse scoring', () {
    expect(
      calculateDast10Score([1, 1, 1, 1, 0, 1, 0, 0, 0, 1]),
      9,
    );
  });

  test('calculateCageAidScore counts yes responses', () {
    expect(calculateCageAidScore([1, 0, 1, 0]), 2);
    expect(cageAidSeverityLabel(2), 'positive_screen');
  });

  test('auditShouldSkipItem skips Q2 and Q3 when Q1 is never', () {
    expect(auditShouldSkipItem(0, []), isFalse);
    expect(auditShouldSkipItem(1, [0]), isTrue);
    expect(auditShouldSkipItem(2, [0]), isTrue);
    expect(auditShouldSkipItem(1, [1]), isFalse);
    expect(auditShouldSkipItem(2, [1, 0]), isFalse);
  });

  test('TestSkippedException describes skipped test', () {
    const exception = TestSkippedException('gad7');
    expect(exception.testId, 'gad7');
    expect(exception.toString(), contains('gad7'));
  });

  test('calculateDass21Scores applies x2 subscale scoring', () {
    final scores = calculateDass21Scores(List<int>.filled(21, 0));
    expect(scores.depression, 0);
    expect(scores.anxiety, 0);
    expect(scores.stress, 0);

    final maxed = calculateDass21Scores(List<int>.filled(21, 3));
    expect(scores.depression, 0);
    expect(maxed.depression, 42);
    expect(maxed.anxiety, 42);
    expect(maxed.stress, 42);
  });

  test('resolveRunnableIds does not fall back to defaults', () {
    expect(
      TestRegistry.resolveRunnableIds(['not-a-real-test']),
      isEmpty,
    );
  });

  test('resolveRunnableIds returns only configured tests', () {
    expect(
      TestRegistry.resolveRunnableIds([TestIds.ghq28]),
      orderedEquals([TestIds.ghq28]),
    );
  });

  test('resolveRunnableIds preserves physician order', () {
    expect(
      TestRegistry.resolveRunnableIds([TestIds.gad7, TestIds.phq9]),
      orderedEquals([TestIds.gad7, TestIds.phq9]),
    );
  });
}
