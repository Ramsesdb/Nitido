import 'dart:convert';

/// The sender of the P2P orders that Binance tells about.
const kP2pSender = 'binance:c2c_p2p';

/// A Binance P2P order: coins sold for money of a bank, or bought with it.
class P2pOrder {
  const P2pOrder({
    required this.isSale,
    required this.asset,
    required this.cryptoAmount,
    required this.fiat,
    required this.total,
  });

  /// The order that Binance sent as [rawText], or null if it is not one or it
  /// does not tell its price.
  static P2pOrder? tryParse(String rawText) {
    final Object? item;
    try {
      item = jsonDecode(rawText);
    } on FormatException {
      return null;
    }
    if (item is! Map) return null;

    final tradeType = item['tradeType'];
    final fiat = item['fiat'];
    final cryptoAmount = double.tryParse('${item['amount']}') ?? 0;
    final total = double.tryParse('${item['totalPrice']}') ?? 0;
    if ((tradeType != 'SELL' && tradeType != 'BUY') ||
        fiat is! String ||
        fiat.isEmpty ||
        cryptoAmount <= 0 ||
        total <= 0) {
      return null;
    }

    return P2pOrder(
      isSale: tradeType == 'SELL',
      asset: '${item['asset'] ?? 'USDT'}'.toUpperCase(),
      cryptoAmount: cryptoAmount,
      fiat: fiat.toUpperCase(),
      total: total,
    );
  }

  /// Whether the user sold the coins: the money of the bank arrives.
  final bool isSale;
  final String asset;

  /// How many coins.
  final double cryptoAmount;

  /// The currency of the bank money, and how much of it.
  final String fiat;
  final double total;

  /// Whether the coins are saved as dollars, like the Binance account.
  bool get isDollar =>
      const {'USD', 'USDT', 'USDC', 'BUSD', 'FDUSD'}.contains(asset);
}
