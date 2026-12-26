import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/models/goal/goal.dart';
import 'package:nitido/core/models/goal/goal_type.enum.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempRoot;

  setUpAll(() async {
    tempRoot = await Directory.systemTemp.createTemp('nitido_goal_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => tempRoot.path,
        );
  });

  tearDownAll(() async {
    await AppDB.instance.close();
    await tempRoot.delete(recursive: true);
  });

  Goal buildGoal({required double initialAmount}) => Goal(
    id: 'goal',
    name: 'Goal',
    amount: 500,
    initialAmount: initialAmount,
    startDate: DateTime(2026),
    type: GoalType.income,
    trFilters: const TransactionFilterSetInDB(id: 'filter'),
  );

  test('a goal without transactions starts at its initial amount', () async {
    final goal = buildGoal(initialAmount: 200);

    expect(await goal.currentValue.first, 200);
    expect(await goal.percentageAlreadyUsed.first, closeTo(0.4, 0.0001));
  });

  test('a goal without initial amount nor transactions is empty', () async {
    expect(await buildGoal(initialAmount: 0).currentValue.first, 0);
  });
}
