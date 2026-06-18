import 'package:flutter_test/flutter_test.dart';
import 'package:kiosk_tests/kiosk_tests.dart';

void main() {
  test('TestSkippedException identifies skipped test', () {
    const exception = TestSkippedException('phq9');
    expect(exception.testId, 'phq9');
    expect(exception.toString(), contains('phq9'));
  });
}
