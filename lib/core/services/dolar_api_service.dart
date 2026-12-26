import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nitido/core/utils/logger.dart';

/// Model for exchange rate from DolarApi.com
class DolarApiRate {
  final String fuente;
  final String nombre;
  final double? compra;
  final double? venta;
  final double promedio;
  final DateTime fechaActualizacion;

  DolarApiRate({
    required this.fuente,
    required this.nombre,
    this.compra,
    this.venta,
    required this.promedio,
    required this.fechaActualizacion,
  });

  factory DolarApiRate.fromJson(Map<String, dynamic> json) {
    return DolarApiRate(
      fuente: json['fuente'] as String,
      nombre: json['nombre'] as String,
      compra: (json['compra'] as num?)?.toDouble(),
      venta: (json['venta'] as num?)?.toDouble(),
      promedio: (json['promedio'] as num).toDouble(),
      fechaActualizacion: DateTime.parse(json['fechaActualizacion'] as String),
    );
  }
}

/// Service to fetch exchange rates from DolarApi.com for Venezuela
class DolarApiService {
  static const String _baseUrl = 'https://ve.dolarapi.com/v1';

  static DolarApiService? _instance;
  static DolarApiService get instance => _instance ??= DolarApiService._();

  DolarApiService._();

  /// Cached rates
  DolarApiRate? _oficialRate;
  DolarApiRate? _paraleloRate;
  DateTime? _lastFetch;

  /// Get the official USD rate
  DolarApiRate? get oficialRate => _oficialRate;

  /// Get the parallel USD rate
  DolarApiRate? get paraleloRate => _paraleloRate;

  /// Fetch all USD rates (official and parallel)
  Future<List<DolarApiRate>> fetchAllRates() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/dolares'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        final rates = jsonList.map((j) => DolarApiRate.fromJson(j)).toList();

        // Cache the rates
        for (final rate in rates) {
          if (rate.fuente == 'oficial') {
            _oficialRate = rate;
          } else if (rate.fuente == 'paralelo') {
            _paraleloRate = rate;
          }
        }
        _lastFetch = DateTime.now();

        Logger.printDebug(
          'DolarApi: Fetched rates - Oficial: ${_oficialRate?.promedio}, '
          'Paralelo: ${_paraleloRate?.promedio}',
        );

        return rates;
      } else {
        Logger.printDebug('DolarApi: Error ${response.statusCode}');
        return [];
      }
    } catch (e) {
      Logger.printDebug('DolarApi: Exception fetching rates: $e');
      return [];
    }
  }

  /// Fetch only the official rate.
  ///
  /// Returns the cached rate if the API call fails (offline fallback).
  Future<DolarApiRate?> fetchOficialRate() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/dolares/oficial'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final rate = DolarApiRate.fromJson(json.decode(response.body));
        _oficialRate = rate;
        _lastFetch = DateTime.now();
        return rate;
      }
    } catch (e) {
      Logger.printDebug('DolarApi: Exception fetching oficial rate: $e');
    }
    // Fallback to cached rate if available
    return _oficialRate;
  }

  /// Fetch only the parallel rate
  Future<DolarApiRate?> fetchParaleloRate() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/dolares/paralelo'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final rate = DolarApiRate.fromJson(json.decode(response.body));
        _paraleloRate = rate;
        _lastFetch = DateTime.now();
        return rate;
      }
    } catch (e) {
      Logger.printDebug('DolarApi: Exception fetching paralelo rate: $e');
    }
    return _paraleloRate;
  }

  /// Cached EUR rates
  DolarApiRate? _eurOficialRate;
  DolarApiRate? _eurParaleloRate;

  DolarApiRate? get eurOficialRate => _eurOficialRate;
  DolarApiRate? get eurParaleloRate => _eurParaleloRate;

  DateTime? _lastEurFetch;

  /// When was the last successful fetch of the EUR rates? One of the two
  /// requests can fail alone.
  DateTime? get lastEurFetchTime => _lastEurFetch;

  /// Dollars per euro in each market, from the last time that both were got
  /// together. An old euro can not be compared with a new dollar.
  double? _eurOficialInDollars;
  double? _eurParaleloInDollars;
  DateTime? _lastPairFetch;

  double? get eurOficialInDollars => _eurOficialInDollars;
  double? get eurParaleloInDollars => _eurParaleloInDollars;
  DateTime? get lastPairFetchTime => _lastPairFetch;

  /// Fetch all EUR rates (official and parallel)
  Future<List<DolarApiRate>> fetchAllEurRates() async {
    try {
      final response = await http
          .get(
            Uri.parse('$_baseUrl/euros'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final List<dynamic> jsonList = json.decode(response.body);
        final rates = jsonList.map((j) => DolarApiRate.fromJson(j)).toList();

        for (final rate in rates) {
          if (rate.fuente == 'oficial') {
            _eurOficialRate = rate;
          } else if (rate.fuente == 'paralelo') {
            _eurParaleloRate = rate;
          }
        }
        _lastEurFetch = DateTime.now();

        Logger.printDebug(
          'DolarApi: Fetched EUR rates - Oficial: ${_eurOficialRate?.promedio}, '
          'Paralelo: ${_eurParaleloRate?.promedio}',
        );

        return rates;
      }
    } catch (e) {
      Logger.printDebug('DolarApi: Exception fetching EUR rates: $e');
    }
    return [];
  }

  /// Fetch all rates (USD + EUR) in one call. Returns whether it got both.
  Future<bool> fetchAll() async {
    final [dollar, euro] = await Future.wait([
      fetchAllRates(),
      fetchAllEurRates(),
    ]);
    if (dollar.isEmpty || euro.isEmpty) return false;

    double? euroInDollars(String fuente) {
      double? find(List<DolarApiRate> rates) => rates
          .where((rate) => rate.fuente == fuente && rate.promedio > 0)
          .firstOrNull
          ?.promedio;

      final bolivarsPerEuro = find(euro);
      final bolivarsPerDollar = find(dollar);

      return bolivarsPerEuro == null || bolivarsPerDollar == null
          ? null
          : bolivarsPerEuro / bolivarsPerDollar;
    }

    _eurOficialInDollars = euroInDollars('oficial');
    _eurParaleloInDollars = euroInDollars('paralelo');
    _lastPairFetch = DateTime.now();

    return true;
  }

  /// When was the last successful fetch of the USD rates?
  DateTime? get lastFetchTime => _lastFetch;

  /// Check if the USD or the EUR rates are stale (older than 1 hour)
  bool get isStale => [_lastFetch, _lastEurFetch].any(
    (date) =>
        date == null ||
        DateTime.now().difference(date) > const Duration(hours: 1),
  );
}
