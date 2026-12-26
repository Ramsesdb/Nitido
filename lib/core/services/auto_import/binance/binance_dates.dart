/// When a movement of Binance was made.
///
/// Each list has it under another name, as milliseconds or, for the
/// withdrawals, as a text in UTC (`2025-04-05 12:00:00`).
DateTime? binanceItemDate(Map<String, dynamic> item) {
  final value =
      item['transactionTime'] ??
      item['createTime'] ??
      item['insertTime'] ??
      item['applyTime'];

  if (value is String && int.tryParse(value) == null) {
    return DateTime.tryParse('${value.replaceFirst(' ', 'T')}Z')?.toLocal();
  }

  final millis = value is int ? value : int.tryParse('$value');
  return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
}
