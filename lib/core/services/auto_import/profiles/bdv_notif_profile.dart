import 'package:nitido/core/models/auto_import/capture_channel.dart';
import 'package:nitido/core/models/auto_import/raw_capture_event.dart';
import 'package:nitido/core/models/auto_import/transaction_proposal.dart';

import 'bank_profile.dart';
import 'movement_text.dart';

/// The apps of BDV on Android, the old one too. They are the ones of
/// `kSupportedBanks`.
const List<String> _bdvPackageCandidates = [
  'com.bancodevenezuela.bdvdigital',
  'com.tralix.bdvmovil',
];

/// Bank profile for Banco de Venezuela (BDV) push notifications.
///
/// It does not look for an exact title: [MovementText] reads any notification of
/// the app.
class BdvNotifProfile implements BankProfile {
  @override
  String get profileId => 'bdv_notif';

  @override
  String get bankName => 'Banco de Venezuela';

  @override
  String get accountMatchName => 'Banco de Venezuela';

  @override
  CaptureChannel get channel => CaptureChannel.notification;

  @override
  List<String> get knownSenders => _bdvPackageCandidates;

  @override
  int get profileVersion => 2;

  @override
  Future<TransactionProposal?> tryParse(
    RawCaptureEvent event, {
    required String? accountId,
  }) async {
    final result = await tryParseWithDetails(event, accountId: accountId);
    return result.transaction;
  }

  @override
  Future<ParseResult> tryParseWithDetails(
    RawCaptureEvent event, {
    required String? accountId,
  }) async {
    final rawText = event.rawText;
    final newlineIdx = rawText.indexOf('\n');
    if (newlineIdx < 0) {
      return ParseResult.failed('Notificación sin cuerpo (solo título)');
    }

    if (rawText.substring(newlineIdx + 1).trim().isEmpty) {
      return ParseResult.failed('Cuerpo de la notificación vacío');
    }

    return MovementText.parse(
      event,
      accountId: accountId,
      parsedBySender: 'bdv_notif_v2_dynamic',
    );
  }
}
