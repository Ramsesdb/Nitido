/// Capture channel from which a bank event was received.
enum CaptureChannel {
  sms('sms'),
  notification('notification'),
  api('api'),
  receiptImage('receiptImage'),
  voice('voice'),

  /// Pasted from the chat of an AI. See `AiPasteImport`.
  ai('ai'),

  /// A value that this version does not know. It is never saved.
  unknown('unknown');

  const CaptureChannel(this.dbValue);

  /// Value stored in the database (matches CHECK constraint on `pending_imports.channel`).
  final String dbValue;

  /// Parse a database value back into a [CaptureChannel].
  static CaptureChannel fromDbValue(String value) => values.firstWhere(
    (channel) => channel.dbValue == value,
    orElse: () => unknown,
  );
}
