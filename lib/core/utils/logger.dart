// ignore: experimental_member_use
import 'package:drift/remote.dart' show DriftRemoteException;
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:nitido/core/utils/crash_reports.dart';
import 'package:sqlite3/common.dart' show SqliteException;

class Logger {
  static void printDebug(Object message) {
    if (kDebugMode) {
      print(message);
    }
  }

  /// Reports an error to Crashlytics, without the data of the user that it could
  /// have. All the reports must go through here.
  static void recordError(
    Object error,
    StackTrace? stack, {
    String? reason,
    bool fatal = false,
  }) {
    if (kDebugMode) {
      print('ERROR: $error\n$stack');
    }

    try {
      // Being unable to report an error should not become another one
      if (Firebase.apps.isEmpty || !CrashReports.isEnabled) return;

      FirebaseCrashlytics.instance
          .recordError(
            withoutUserData(error),
            stack,
            reason: reason,
            printDetails: false,
            fatal: fatal,
          )
          .ignore();
    } catch (_) {}
  }

  /// Description of the [error] to send out of the device.
  ///
  /// The errors of the database have the values of the query (titles, notes,
  /// amounts...), and the ones of a wrong format, the text that was read.
  @visibleForTesting
  static String withoutUserData(Object error) {
    if (error is DriftRemoteException) {
      return withoutUserData(error.remoteCause);
    }

    if (error is SqliteException) {
      final statement = error.causingStatement;

      return [
        'SqliteException(${error.extendedResultCode})',
        _withoutLiterals(error.message),
        ?error.explanation,
        // After the first quote there may be values, not necessarily well escaped
        if (statement != null) _withoutLiterals(statement.split("'").first),
      ].join(': ');
    }

    if (error is FormatException) {
      return 'FormatException: ${_withoutLiterals(error.message)}';
    }

    // Also when the error of the database was wrapped in another one
    return error.toString().split('Causing statement').first;
  }

  /// Without the numbers, and without the fragments that SQLite quotes in its
  /// messages. In a statement, what has double quotes are the columns.
  static String _withoutLiterals(String text) => text
      .replaceAll(RegExp('near ".*"', dotAll: true), 'near ?')
      .replaceAll(RegExp("'.*'?", dotAll: true), '?')
      .replaceAll(RegExp(r'(?<!\w)\d+(\.\d+)?'), '?');
}
