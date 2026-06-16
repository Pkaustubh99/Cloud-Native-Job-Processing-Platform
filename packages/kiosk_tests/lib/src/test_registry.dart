import 'package:kiosk_core/kiosk_core.dart';

import 'kiosk_test.dart';
import 'tests/asrm_test.dart';
import 'tests/attention_test.dart';
import 'tests/counting_test.dart';
import 'tests/gad7_test.dart';
import 'tests/ghq12_test.dart';
import 'tests/ghq28_test.dart';
import 'tests/go_no_go_test.dart';
import 'tests/k10_test.dart';
import 'tests/memory_test.dart';
import 'tests/phq9_test.dart';
import 'tests/pss_test.dart';
import 'tests/rses_test.dart';

abstract final class TestRegistry {
  static final Map<String, KioskTest> _tests = {
    TestIds.ghq12: Ghq12Test(),
    TestIds.ghq28: Ghq28Test(),
    TestIds.phq9: Phq9Test(),
    TestIds.gad7: Gad7Test(),
    TestIds.pss: PssTest(),
    TestIds.rses: RsesTest(),
    TestIds.k10: K10Test(),
    TestIds.asrm: AsrmTest(),
    TestIds.goNoGo: GoNoGoTest(),
    TestIds.attention: AttentionTest(),
    TestIds.memory: MemoryTest(),
    TestIds.counting: CountingTest(),
  };

  static KioskTest? get(String id) => _tests[id];

  static List<KioskTest> resolveOrdered(List<String> enabledIds) {
    return [
      for (final id in enabledIds)
        if (_tests[id]?.isActive == true) _tests[id]!,
    ];
  }

  /// IDs the kiosk can actually run, preserving physician order.
  ///
  /// Uses only [configuredIds] — never falls back to default test lists.
  static List<String> resolveRunnableIds(List<String> configuredIds) {
    return resolveOrdered(configuredIds).map((test) => test.id).toList();
  }

  static List<KioskTest> allActive() {
    return [
      for (final id in TestIds.activeForSessions)
        if (_tests[id]?.isActive == true) _tests[id]!,
    ];
  }
}
