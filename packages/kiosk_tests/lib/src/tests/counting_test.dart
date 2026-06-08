import 'package:kiosk_core/kiosk_core.dart';

import '../games/counting_game.dart';
import '../kiosk_test.dart';
import '../test_context.dart';
import 'game_test_runner.dart';

class CountingTest implements KioskTest {
  @override
  String get id => TestIds.counting;

  @override
  String get displayName => TestIds.displayName(id);

  @override
  bool get isActive => true;

  @override
  Future<TestRunResult> run(TestContext context) => runGameTest(
        context: context,
        testId: id,
        buildGame: () => const CountingGame(),
      );
}
