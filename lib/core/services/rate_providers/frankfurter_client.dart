import 'dart:convert';

import 'package:http/http.dart' as http;

/// Rates of https://frankfurter.dev, that gathers the ones that the central
/// banks publish.
class FrankfurterClient {
  static const _timeout = Duration(seconds: 10);

  /// How many units of [currencyCode] one US dollar buys, or `null` when
  /// Frankfurter does not have that currency.
  ///
  /// Throws if there is no connection or the answer is not the expected one.
  Future<double?> fetchUnitsPerDollar(String currencyCode) async {
    // The base is the dollar because most of the currencies are worth less, and
    // the rate comes rounded: 1 USD = 3897.45 COP is more precise than
    // 1 COP = 0.00026 USD
    final url = Uri.https(
      'api.frankfurter.dev',
      'v2/rate/usd/${currencyCode.toLowerCase()}',
    );

    final response = await http.get(url).timeout(_timeout);

    // Currency without rates, or that it does not know at all
    if (response.statusCode == 404 || response.statusCode == 422) return null;

    if (response.statusCode != 200) {
      throw http.ClientException('HTTP ${response.statusCode}', url);
    }

    final rate =
        ((jsonDecode(response.body) as Map<String, dynamic>)['rate'] as num)
            .toDouble();

    if (rate <= 0) throw FormatException('Rate of $currencyCode', rate);

    return rate;
  }
}
