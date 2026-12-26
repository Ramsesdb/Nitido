import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nitido/app/onboarding/bank_options.dart';
import 'package:nitido/core/database/app_db.dart';
import 'package:nitido/core/database/services/category/category_service.dart';
import 'package:nitido/core/models/account/account.dart';
import 'package:nitido/core/services/firebase_sync_service.dart';
import 'package:nitido/core/utils/logger.dart';
import 'package:nitido/core/utils/uuid.dart';

/// Seeds the Venezuelan bank accounts that the user picked and some useful tags.
/// The categories are the default ones of the app, see [CategoryService].
///
/// Idempotent: skips entirely if any accounts already exist in the database.
class PersonalVESeeder {
  /// Run the full seed: accounts and tags. Everything is saved, or nothing.
  ///
  /// [selectedBankIds] controls which optional bank accounts are created.
  /// Accounts for "Efectivo Bs" and "Efectivo USD" are always created.
  /// Pass an empty list to create only the always-on accounts.
  ///
  /// [alsoUsdForBank] (key = bank id) marks banks for which the user — in
  /// DUAL currency mode — also wants a second USD account in addition to
  /// the native VES one. Only honoured for banks with `supportsBoth =
  /// true`. Ignored for non-VES banks and for keys not in
  /// [selectedBankIds].
  ///
  /// [currencyMode] is the raw s02 selection (`'USD'`, `'VES'` or
  /// `'DUAL'`). When the user picked `'USD'` and the bank has
  /// `supportsBoth = true`, both VES and USD accounts are created
  /// automatically (in Venezuela a USD account requires the underlying
  /// VES account).
  ///
  /// Safe to call multiple times — if accounts already exist the method
  /// returns immediately without inserting anything.
  static Future<void> seedAll({
    List<String> selectedBankIds = const [],
    Map<String, bool> alsoUsdForBank = const <String, bool>{},
    String currencyMode = 'USD',
  }) async {
    final db = AppDB.instance;

    final (accounts, tags) = await db.transaction(() async {
      // ── Idempotency guard ─────────────────────────────────────────────
      final existingAccounts = await db.select(db.accounts).get();
      if (existingAccounts.isNotEmpty) {
        Logger.printDebug(
          '[PersonalVESeeder] ${existingAccounts.length} accounts already '
          'exist, skipping seed.',
        );
        return (const <AccountInDB>[], const <TagInDB>[]);
      }

      final accounts = _buildAccounts(
        selectedBankIds: selectedBankIds,
        alsoUsdForBank: alsoUsdForBank,
        currencyMode: currencyMode,
      );
      final existingTags = {
        for (final tag in await db.select(db.tags).get()) ...[tag.id, tag.name],
      };
      final tags = _tags
          .where(
            (tag) =>
                !existingTags.contains(tag.id) &&
                !existingTags.contains(tag.name),
          )
          .toList();

      await db.batch((batch) {
        batch.insertAll(db.accounts, accounts);
        batch.insertAll(db.tags, tags);
      });

      return (accounts, tags);
    });

    // Not before, as the transaction could still be reverted
    for (final account in accounts) {
      unawaited(FirebaseSyncService.instance.pushAccount(account));
    }
    for (final tag in tags) {
      unawaited(FirebaseSyncService.instance.pushTag(tag));
    }

    Logger.printDebug('[PersonalVESeeder] Seed completed successfully.');
  }

  // ====================================================================
  // Accounts
  // ====================================================================

  /// Legacy account names preserved so that historical bank IDs override the
  /// generic naming convention and emit fixed names.
  static const Map<String, List<_LegacyAccountSpec>> _legacyAccountSpecs = {
    'bdv': [
      _LegacyAccountSpec(
        name: 'Banco de Venezuela',
        currencyId: 'VES',
        iconId: 'account_balance',
        color: '1A237E',
        order: 1,
      ),
    ],
    'banesco': [
      _LegacyAccountSpec(
        name: 'Banesco',
        currencyId: 'VES',
        iconId: 'account_balance',
        color: '003087',
        order: 3,
      ),
    ],
    'mercantil': [
      _LegacyAccountSpec(
        name: 'Mercantil',
        currencyId: 'VES',
        iconId: 'account_balance',
        color: 'B71C1C',
        order: 4,
      ),
    ],
    'provincial': [
      _LegacyAccountSpec(
        name: 'Provincial',
        currencyId: 'VES',
        iconId: 'account_balance',
        color: '2E7D32',
        order: 5,
      ),
    ],
    // BNC historically seeded two VES accounts (#1, #2). Preserve that for
    // the balance-restoration path; the alsoUsd flag still adds a third
    // USD account on top when DUAL.
    'bnc': [
      _LegacyAccountSpec(
        name: 'Banco Nacional de Credito #1',
        currencyId: 'VES',
        iconId: 'account_balance',
        color: '00838F',
        order: 6,
      ),
      _LegacyAccountSpec(
        name: 'Banco Nacional de Credito #2',
        currencyId: 'VES',
        iconId: 'account_balance',
        color: '00695C',
        order: 7,
      ),
    ],
    'banplus': [
      _LegacyAccountSpec(
        name: 'Banplus',
        currencyId: 'VES',
        iconId: 'account_balance',
        color: 'EF6C00',
        order: 8,
      ),
    ],
    'bicentenario': [
      _LegacyAccountSpec(
        name: 'Bicentenario',
        currencyId: 'VES',
        iconId: 'account_balance',
        color: 'C62828',
        order: 9,
      ),
    ],
    'bancamiga': [
      _LegacyAccountSpec(
        name: 'Bancamiga',
        currencyId: 'VES',
        iconId: 'account_balance',
        color: '6A1B9A',
        order: 10,
      ),
    ],
    'binance': [
      _LegacyAccountSpec(
        name: 'Binance',
        currencyId: 'USD',
        iconId: 'universal_currency_alt',
        color: 'F3BA2F',
        order: 11,
      ),
    ],
    'zinli': [
      _LegacyAccountSpec(
        name: 'Zinli',
        currencyId: 'USD',
        iconId: 'credit_card',
        color: '6A1B9A',
        order: 12,
      ),
    ],
    'reserve': [
      _LegacyAccountSpec(
        name: 'Reserve',
        currencyId: 'USD',
        iconId: 'wallet',
        color: '1565C0',
        order: 13,
      ),
    ],
    'paypal': [
      _LegacyAccountSpec(
        name: 'PayPal',
        currencyId: 'USD',
        iconId: 'payment',
        color: '003087',
        order: 14,
      ),
    ],
  };

  /// Build the optional bank accounts for the given selection. Banks are
  /// resolved against [_legacyAccountSpecs] first (preserving legacy names
  /// for the balance-restoration path); banks without a legacy spec fall
  /// back to a generic 1-account-per-bank scheme using `BankOption.name`,
  /// `defaultCurrency`, color and icon.
  ///
  /// When [alsoUsdForBank] marks a VES bank with `supportsBoth = true`, a
  /// second USD account named "${bank.name} USD" is created. When that
  /// happens, the primary VES account is renamed to "${bank.name} Bs" to
  /// avoid ambiguity. Bank icons are kept lowercase Material names.
  ///
  /// When [currencyMode] is `'USD'` and the bank has `supportsBoth = true`,
  /// both VES and USD accounts are created automatically — in Venezuelan
  /// banking a USD account requires the underlying VES account.
  static List<AccountInDB> _buildAccounts({
    required List<String> selectedBankIds,
    required Map<String, bool> alsoUsdForBank,
    required String currencyMode,
  }) {
    final now = DateTime.now();
    final selected = selectedBankIds.toSet();
    int displayOrderCounter = 100; // generic banks start after legacy slots

    final optionalAccounts = <AccountInDB>[];

    for (final bank in kBanks) {
      if (!selected.contains(bank.id)) continue;

      // Create both VES+USD when:
      //  1. DUAL mode and user explicitly toggled "also USD", OR
      //  2. USD mode and the bank supports both currencies (VE banks
      //     require the VES account to hold a USD sub-account).
      final wantsAlsoUsd =
          bank.supportsBoth &&
          bank.defaultCurrency == 'VES' &&
          ((alsoUsdForBank[bank.id] ?? false) || currencyMode == 'USD');

      final legacySpecs = _legacyAccountSpecs[bank.id];
      if (legacySpecs != null) {
        // Legacy path: emit each pre-defined spec verbatim, keeping the
        // historical names and orders. BDV historically also emitted a
        // "Banco de Venezuela USD" tile; we now drive that off
        // `wantsAlsoUsd`.
        for (final spec in legacySpecs) {
          optionalAccounts.add(
            AccountInDB(
              id: generateUUID(),
              name: spec.name,
              displayOrder: spec.order,
              type: AccountType.normal,
              currencyId: spec.currencyId,
              iniValue: 0,
              date: now,
              iconId: spec.iconId,
              color: spec.color,
            ),
          );
        }
        if (wantsAlsoUsd) {
          // The legacy USD twin uses the bank's display name + " USD".
          // The first legacy spec drives the icon/color so the twin looks
          // like the primary tile.
          final primary = legacySpecs.first;
          optionalAccounts.add(
            AccountInDB(
              id: generateUUID(),
              name: '${bank.name} USD',
              displayOrder: primary.order + 1,
              type: AccountType.normal,
              currencyId: 'USD',
              iniValue: 0,
              date: now,
              iconId: primary.iconId,
              color: primary.color,
            ),
          );
        }
        continue;
      }

      // Generic path: one account in the bank's native currency. If the
      // user asked for both currencies, suffix the VES account with " Bs"
      // and add a second " USD" account.
      final colorHex = _hexFromColor(bank.color);
      final iconId = _iconIdFromBank(bank);
      final baseOrder = displayOrderCounter;
      displayOrderCounter += 2;

      if (wantsAlsoUsd) {
        optionalAccounts.add(
          AccountInDB(
            id: generateUUID(),
            name: '${bank.name} Bs',
            displayOrder: baseOrder,
            type: AccountType.normal,
            currencyId: 'VES',
            iniValue: 0,
            date: now,
            iconId: iconId,
            color: colorHex,
          ),
        );
        optionalAccounts.add(
          AccountInDB(
            id: generateUUID(),
            name: '${bank.name} USD',
            displayOrder: baseOrder + 1,
            type: AccountType.normal,
            currencyId: 'USD',
            iniValue: 0,
            date: now,
            iconId: iconId,
            color: colorHex,
          ),
        );
      } else {
        optionalAccounts.add(
          AccountInDB(
            id: generateUUID(),
            name: bank.name,
            displayOrder: baseOrder,
            type: AccountType.normal,
            currencyId: bank.defaultCurrency,
            iniValue: 0,
            date: now,
            iconId: iconId,
            color: colorHex,
          ),
        );
      }
    }

    // ── Always-on accounts ──────────────────────────────────────────────
    final alwaysOnAccounts = <AccountInDB>[
      AccountInDB(
        id: generateUUID(),
        name: 'Efectivo USD',
        displayOrder: 20,
        type: AccountType.normal,
        currencyId: 'USD',
        iniValue: 0,
        date: now,
        iconId: 'wallet',
        color: '388E3C',
      ),
      AccountInDB(
        id: generateUUID(),
        name: 'Efectivo Bs',
        displayOrder: 21,
        type: AccountType.normal,
        currencyId: 'VES',
        iniValue: 0,
        date: now,
        iconId: 'wallet',
        color: '795548',
      ),
    ];

    return [...optionalAccounts, ...alwaysOnAccounts];
  }

  /// Convert a Flutter [Color] to the 6-character hex string the DB stores
  /// (no leading `#`, no alpha component).
  static String _hexFromColor(Color color) {
    // Use the deprecated-free 8-bit channel accessors; mask out alpha.
    final int rgb = color.toARGB32() & 0x00FFFFFF;
    return rgb.toRadixString(16).padLeft(6, '0').toUpperCase();
  }

  /// Map a [BankOption.icon] to the lowercase Material icon name the DB
  /// stores. Falls back to `'account_balance'` for unrecognised icons.
  static String _iconIdFromBank(BankOption bank) {
    final icon = bank.icon;
    if (icon == Icons.wallet) return 'wallet';
    if (icon == Icons.payment) return 'payment';
    if (icon == Icons.currency_bitcoin) return 'universal_currency_alt';
    if (icon == Icons.account_balance_wallet) return 'wallet';
    return 'account_balance';
  }

  // ====================================================================
  // Tags
  // ====================================================================

  static const _tags = [
    TagInDB(
      id: 'pve_tag_personal',
      name: 'personal',
      color: '7B1FA2',
      displayOrder: 3,
    ),
    TagInDB(
      id: 'pve_tag_emergencia',
      name: 'emergencia',
      color: 'D32F2F',
      displayOrder: 5,
    ),
    TagInDB(
      id: 'pve_tag_inversion',
      name: 'inversion',
      color: 'FF8F00',
      displayOrder: 6,
    ),
    TagInDB(
      id: 'pve_tag_binance',
      name: 'binance',
      color: 'F9A825',
      displayOrder: 7,
    ),
  ];
}

/// Snapshot of the historical hardcoded account definitions for banks whose
/// names must be preserved verbatim. New banks added to [kBanks] without a
/// legacy spec fall back to the generic naming scheme.
class _LegacyAccountSpec {
  final String name;
  final String currencyId;
  final String iconId;
  final String color;
  final int order;

  const _LegacyAccountSpec({
    required this.name,
    required this.currencyId,
    required this.iconId,
    required this.color,
    required this.order,
  });
}
