import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:nitido/core/services/statement_import/models/extracted_row.dart';

part 'matching_result.g.dart';

@CopyWith()
class MatchingResult {
  final ExtractedRow row;
  final bool existsInApp;
  final bool isPreFresh;
  final String? matchedTransactionId;

  /// Whether the transaction that it matches is of the previous or the next
  /// day, so it could be another one
  final bool isOnOtherDay;

  const MatchingResult({
    required this.row,
    required this.existsInApp,
    required this.isPreFresh,
    this.matchedTransactionId,
    this.isOnOtherDay = false,
  });
}
