import 'dart:async';
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/services/auto_import/binance/binance_api_client.dart';
import 'package:nitido/core/services/auto_import/binance/binance_credentials_store.dart';
import 'package:nitido/core/services/auto_import/capture/binance_api_capture_source.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';

/// A Binance whose balances and movements are written by the test.
///
/// As the real one, it only returns what was created in the period that is
/// asked, and in pages.
class FakeBinance {
  double spotUsdt = 0;
  double fundingUsdt = 0;
  Map<String, double> otherAssets = {};
  Map<String, double> prices = {};

  /// The answer to the requests of the Funding wallet, when it is an error.
  ({int status, int code})? fundingError;

  /// The status of the price requests, when it is an error.
  int? priceError;

  final p2p = <Map<String, dynamic>>[];
  final pay = <Map<String, dynamic>>[];
  final withdrawals = <Map<String, dynamic>>[];

  /// Refuses the P2P requests that start before this.
  DateTime? oldestP2p;

  /// The status of the refused ones.
  int refusedStatus = 400;

  /// The requests wait until it completes.
  Completer<void>? gate;

  /// Runs before answering each request.
  Future<void> Function(Uri url)? onRequest;

  final requests = <Uri>[];

  Iterable<Uri> requestsTo(String path) =>
      requests.where((r) => r.path.contains(path));

  Future<BinanceApiCaptureSource> createSource([
    AppDB? db,
    FirebaseSyncService? sync,
  ]) async {
    FlutterSecureStorage.setMockInitialValues({});
    final store = BinanceCredentialsStore.forTesting(
      const FlutterSecureStorage(),
    );
    await store.save(apiKey: 'fake_key', apiSecret: 'fake_secret');

    return BinanceApiCaptureSource(
      db: db,
      sync: sync,
      client: BinanceApiClient(
        credentialsStore: store,
        httpClient: MockClient(_answer),
        baseUrl: 'https://mock.binance.test',
      ),
    );
  }

  static void addP2p(
    List<Map<String, dynamic>> list,
    String id,
    DateTime created, {
    String status = 'COMPLETED',
    String type = 'SELL',
    String amount = '50.00',
  }) => list.add({
    'orderNumber': id,
    'tradeType': type,
    'asset': 'USDT',
    'fiat': 'VES',
    'amount': amount,
    'totalPrice': '5000.00',
    'counterPartNickName': 'tester',
    'createTime': created.millisecondsSinceEpoch,
    'orderStatus': status,
  });

  Future<http.Response> _answer(http.Request request) async {
    requests.add(request.url);
    await onRequest?.call(request.url);
    await gate?.future;

    final path = request.url.path;
    final query = request.url.queryParameters;

    http.Response ok(Object body) => http.Response(jsonEncode(body), 200);

    List<Map<String, dynamic>> slice(
      List<Map<String, dynamic>> items,
      String from,
      String to,
      String date,
    ) {
      final since = int.parse(query[from]!);
      final until = int.parse(query[to]!);
      final size = int.parse(query['rows'] ?? query['limit']!);
      final skip = (int.parse(query['page'] ?? '1') - 1) * size;

      return items
          .where((i) => i[date] >= since && i[date] <= until)
          .skip(skip)
          .take(size)
          .toList();
    }

    if (path == '/api/v3/time') {
      return ok({'serverTime': DateTime.now().millisecondsSinceEpoch});
    }
    if (path.contains('c2c')) {
      if (oldestP2p case final oldest?
          when int.parse(query['startTimestamp']!) <
              oldest.millisecondsSinceEpoch) {
        return http.Response(
          jsonEncode({'code': -9000, 'msg': 'x'}),
          refusedStatus,
        );
      }
      return ok({
        'data': slice(p2p, 'startTimestamp', 'endTimestamp', 'createTime'),
      });
    }
    if (path.contains('pay/transactions')) {
      return ok({
        'data': slice(pay, 'startTime', 'endTime', 'transactionTime'),
      });
    }
    if (path.contains('capital/withdraw')) {
      return ok(int.parse(query['offset']!) > 0 ? [] : withdrawals);
    }
    if (path.contains('capital/deposit')) return ok([]);
    if (path == '/api/v3/account') {
      return ok({
        'balances': [
          {'asset': 'USDT', 'free': '$spotUsdt', 'locked': '0'},
          for (final MapEntry(:key, :value) in otherAssets.entries)
            {'asset': key, 'free': '$value', 'locked': '0'},
        ],
      });
    }
    if (path.contains('get-funding-asset')) {
      if (fundingError case (:final status, :final code)) {
        return http.Response(jsonEncode({'code': code, 'msg': 'x'}), status);
      }
      return ok([
        {'asset': 'USDT', 'free': '$fundingUsdt'},
      ]);
    }
    if (path.contains('ticker/price')) {
      if (priceError case final status?) {
        return http.Response(jsonEncode({'code': -1001}), status);
      }
      final asset = query['symbol']!.replaceAll('USDT', '');
      return prices.containsKey(asset)
          ? ok({'price': '${prices[asset]}'})
          : http.Response(jsonEncode({'code': -1121}), 400);
    }
    return ok({'data': []});
  }
}
