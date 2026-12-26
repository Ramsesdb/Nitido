import 'package:flutter/material.dart';
import 'package:nitido/core/presentation/helpers/snackbar.dart';
import 'package:nitido/core/services/rate_providers/rate_refresh_service.dart';
import 'package:nitido/i18n/generated/translations.g.dart';

/// Downloads the current exchange rates and tells the user the result.
Future<void> refreshExchangeRates(BuildContext context) async {
  final t = Translations.of(context).currencies.exchange_rate_refresh;

  NitidoSnackbar.info(SnackbarParams(t.updating));

  final RateRefreshResult result;

  try {
    result = await RateRefreshService.instance.refreshNow();
  } catch (e) {
    NitidoSnackbar.error(SnackbarParams.fromError(e));
    return;
  }

  if (result.failed.isNotEmpty) {
    result.updated.isEmpty
        ? NitidoSnackbar.error(SnackbarParams(t.error))
        : NitidoSnackbar.warning(
            SnackbarParams(t.partial(currencies: result.failed.join(', '))),
          );
  } else if (result.unavailable.isNotEmpty) {
    NitidoSnackbar.warning(
      SnackbarParams(t.unavailable(currencies: result.unavailable.join(', '))),
    );
  } else {
    NitidoSnackbar.success(SnackbarParams(t.success));
  }
}
