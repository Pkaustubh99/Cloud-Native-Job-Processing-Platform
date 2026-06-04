import 'package:kiosk_core/kiosk_core.dart';

import 'kiosk_test.dart';
import 'tests/asrm_test.dart';
import 'tests/gad7_test.dart';
import 'tests/phq9_test.dart';

abstract final class TestRegistry {
  static final Map<String, KioskTest> _tests = {
    TestIds.phq9: Phq9Test(),
    TestIds.gad7: Gad7Test(),
    TestIds.asrm: AsrmTest(),
  };

  static KioskTest? get(String id) => _tests[id];

  static List<KioskTest> resolveOrdered(List<String> enabledIds) {
    return [
      for (final id in enabledIds)
        if (_tests[id]?.isActive == true) _tests[id]!,
    ];
  }
}
