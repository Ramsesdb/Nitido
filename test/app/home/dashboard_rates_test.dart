import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
// ignore: implementation_imports
import 'package:google_fonts/src/google_fonts_base.dart' as fonts;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nitido/app/home/dashboard.page.dart';
import 'package:nitido/core/database/services/app-data/app_data_service.dart';
import 'package:nitido/core/database/services/user-setting/user_setting_service.dart';

import '../../support/app_database.dart';
import '../../support/app_widget.dart';

void main() {
  useAppDatabase();

  testWidgets('gets the rates that were missing when the app started', (
    tester,
  ) async {
    fonts.httpClient = MockClient((_) => Completer<http.Response>().future);
    await tester.runAsync(() async {
      await UserSettingService.instance.initializeGlobalStateMap();
      await AppDataService.instance.initializeGlobalStateMap();
      await addAccount('bolivars', currency: 'VES');
    });

    final requests = <String>[];
    await http.runWithClient(
      () => pumpPage(tester, const DashboardPage()),
      () => MockClient((request) async {
        requests.add(request.url.path);
        return http.Response('', 500);
      }),
    );

    expect(requests, contains(endsWith('/dolares')));
    await closePage(tester);
  });
}
