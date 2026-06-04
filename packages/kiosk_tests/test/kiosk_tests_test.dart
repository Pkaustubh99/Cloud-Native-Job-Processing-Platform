import 'package:kiosk_core/kiosk_core.dart';
import 'package:kiosk_tests/kiosk_tests.dart';
import 'package:test/test.dart';

void main() {
  test('ASRM test is inactive', () {
    final asrm = TestRegistry.get(TestIds.asrm)!;
    expect(asrm.isActive, isFalse);
  });
}
