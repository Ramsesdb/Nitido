/// Exception thrown when the Binance API returns an error response.
class BinanceApiException implements Exception {
  /// Binance error code (e.g. -2014 for invalid API key format).
  final int code;

  /// Binance error message.
  final String message;

  /// HTTP status of the response, if there was one.
  final int? status;

  const BinanceApiException({
    required this.code,
    required this.message,
    this.status,
  });

  /// -1021: the clock of the phone is wrong.
  static const _wrongTime = -1021;

  /// Whether Binance does not accept what was asked, so asking for the same
  /// again is useless.
  bool get isRefused => status == 400 && code != _wrongTime;

  @override
  String toString() => 'BinanceApiException(code: $code, msg: $message)';
}
