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
}
