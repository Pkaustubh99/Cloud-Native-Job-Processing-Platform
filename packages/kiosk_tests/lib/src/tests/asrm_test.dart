import 'package:kiosk_core/kiosk_core.dart';

import '../kiosk_test.dart';
import '../test_context.dart';

/// Altman Self-Rating Mania Scale — inactive stub.
class AsrmTest implements KioskTest {
  @override
  String get id => TestIds.asrm;

  @override
  String get displayName => TestIds.displayName(id);

  @override
  bool get isActive => false;

  @override
  Future<TestRunResult> run(TestContext context) async {
    throw UnimplementedError('ASRM is not enabled in MVP.');
  }
}
