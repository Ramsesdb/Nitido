import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/presentation/widgets/confirm_dialog.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

void main() {
  testWidgets('confirms even if the caller was unmounted meanwhile', (
    tester,
  ) async {
    final showCaller = ValueNotifier(true);
    late BuildContext callerContext;

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: ValueListenableBuilder(
            valueListenable: showCaller,
            builder: (_, show, _) => show
                ? Builder(
                    builder: (context) {
                      callerContext = context;
                      return const SizedBox();
                    },
                  )
                : const SizedBox.shrink(key: Key('gone')),
          ),
        ),
      ),
    );

    bool? result;
    final dialog = confirmDialog(
      callerContext,
      dialogTitle: 'Delete',
      contentParagraphs: const [Text('Sure?')],
      confirmationText: 'Continue',
    );
    unawaited(dialog.then((value) => result = value));
    await tester.pumpAndSettle();

    showCaller.value = false;
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(find.text('Continue'), findsNothing);
  });
}
