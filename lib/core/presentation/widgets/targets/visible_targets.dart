import 'package:nitido/core/database/services/account/account_service.dart';
import 'package:nitido/core/database/services/user-setting/hidden_mode_service.dart';
import 'package:nitido/core/models/mixins/financial_target_mixin.dart';
import 'package:rxdart/rxdart.dart';

/// The [targets] that can be shown according to the Hidden Mode.
///
/// While it is locked, the ones of a hidden account are left out, and the rest
/// do not count the transactions of the hidden accounts.
///
/// It can be listened to again, as the tabs do when they come back.
Stream<List<T>> watchVisibleTargets<T extends FinancialTarget>(
  Stream<List<T>> targets,
) => Rx.defer(
  () => Rx.combineLatest3(
    targets,
    HiddenModeService.instance.visibleAccountIdsStream,
    AccountService.instance.getAccounts(),
    (targets, visibleIds, accounts) {
      final hiddenIds = accounts
          .map((account) => account.id)
          .toSet()
          .difference(visibleIds.toSet());

      if (hiddenIds.isEmpty) return targets;

      return [
        for (final target in targets)
          if (!(target.trFilters.accountsIDs?.any(hiddenIds.contains) ?? false))
            target.withoutAccounts(hiddenIds) as T,
      ];
    },
  ),
  reusable: true,
);
