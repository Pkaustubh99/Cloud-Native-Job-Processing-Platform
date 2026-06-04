import 'package:kiosk_core/kiosk_core.dart';

import '../kiosk_test.dart';
import '../test_context.dart';

/// Altman Self-Rating Mania Scale (ASRM) — **inactive stub** for a later iteration.
///
/// When implementing: 5 items, typical ASRM wording; same metrics shape as PHQ-9/GAD-7
/// (per-item value + responseTimeMs, totalScore, totalDurationMs).
class AsrmTest implements KioskTest {
  @override
  String get id => TestIds.asrm;

  @override
  String get displayName => 'ASRM';

  /// Disabled until Altman scale UI and copy are added.
  @override
  bool get isActive => false;

  @override
  Future<TestRunResult> run(TestContext context) async {
    throw UnimplementedError(
      'ASRM is not enabled in MVP. Set isActive to true and implement items.',
    );
  }
}
