import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/app/transactions/animate_fab.dart';

void main() {
  const button = MaterialApp(home: AnimateFABDelayed(fab: Icon(Icons.add)));

  testWidgets('the delayed button appears after the delay', (tester) async {
    await tester.pumpWidget(button);
    expect(find.byIcon(Icons.add), findsNothing);

    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byIcon(Icons.add), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('the page can be closed before the button appears', (
    tester,
  ) async {
    await tester.pumpWidget(button);
    await tester.pumpWidget(const MaterialApp(home: SizedBox()));

    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });
}
