import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_tests/kiosk_tests.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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

  test('resolveRunnableIds falls back to defaults when configured ids are unknown', () {
    expect(
      TestRegistry.resolveRunnableIds(['PHQ-9', 'not-a-real-test']),
      contains(TestIds.phq9),
    );
  });

  test('resolveRunnableIds preserves physician order', () {
    expect(
      TestRegistry.resolveRunnableIds([TestIds.gad7, TestIds.phq9]),
      orderedEquals([TestIds.gad7, TestIds.phq9]),
    );
  });
}
