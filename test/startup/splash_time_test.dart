import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'startup_support.dart';

void main() {
  testWidgets('the splash goes away as soon as the UI is ready', (
    tester,
  ) async {
    late List<Object> escaped;
    late bool mounted;
    late bool released;
    final clock = Stopwatch();
    // Fonts and images do not load in the tests
    final hook = FlutterError.onError;
    FlutterError.onError = (_) {};
    await tester.runAsync(() async {
      useTempDocuments();
      escaped = launchApp(tester);
      mounted = await waitFor(() => uiMounted);
      clock.start();
      released = await waitFor(() => splashReleased);
      clock.stop();
    });
    await closeApp(tester);
    FlutterError.onError = hook;
    expect((mounted, released), (true, true), reason: '$escaped');
    expect(clock.elapsedMilliseconds, lessThan(600));
  });
}
