import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_tests/kiosk_tests.dart';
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
