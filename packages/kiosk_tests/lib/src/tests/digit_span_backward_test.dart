import 'package:kiosk_core/kiosk_core.dart';

import '../games/digit_span_backward_game.dart';
import '../kiosk_test.dart';
import '../test_context.dart';
import 'game_test_runner.dart';

class DigitSpanBackwardTest implements KioskTest {
  @override
  String get id => TestIds.digitSpanBack;

  @override
  String get displayName => TestIds.displayName(id);

  @override
  bool get isActive => true;

  @override
  Future<TestRunResult> run(TestContext context) => runGameTest(
        context: context,
        testId: id,
        buildGame: () => const DigitSpanBackwardGame(),
      );
}
