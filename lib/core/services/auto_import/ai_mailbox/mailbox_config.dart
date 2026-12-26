import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The connection with the mailbox of the AI (see `connector/README.md`).
class MailboxConfig {
  const MailboxConfig({
    required this.appKey,
    required this.aiKey,
    this.address,
    this.sharedAccounts,
    this.sharedCategories = const {},
    this.expiredSeen = 0,
  });

  /// To set it up: two keys, long, random and different.
  factory MailboxConfig.create() =>
      MailboxConfig(appKey: _newKey(), aiKey: _newKey());

  static String _newKey() {
    final random = Random.secure();
    final bytes = List.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }

  /// Opens what only the app can do.
  final String appKey;

  /// The one that the user gives to their AI.
  final String aiKey;

  /// Origin of the server, once a test of the connection has succeeded.
  final String? address;

  /// Ids of what the user shared the last time. Null until they choose.
  final Set<String>? sharedAccounts;
  final Set<String> sharedCategories;

  /// How many of the proposals that expired in the server the user knows about.
  final int expiredSeen;

  MailboxConfig copyWith({
    String? address,
    Set<String>? sharedAccounts,
    Set<String>? sharedCategories,
    int? expiredSeen,
  }) => MailboxConfig(
    appKey: appKey,
    aiKey: aiKey,
    address: address ?? this.address,
    sharedAccounts: sharedAccounts ?? this.sharedAccounts,
    sharedCategories: sharedCategories ?? this.sharedCategories,
    expiredSeen: expiredSeen ?? this.expiredSeen,
  );

  Map<String, Object?> toJson() => {
    'appKey': appKey,
    'aiKey': aiKey,
    'address': address,
    'sharedAccounts': sharedAccounts?.toList(),
    'sharedCategories': sharedCategories.toList(),
    'expiredSeen': expiredSeen,
  };

  factory MailboxConfig.fromJson(Map<String, dynamic> json) => MailboxConfig(
    appKey: json['appKey'] as String,
    aiKey: json['aiKey'] as String,
    address: json['address'] as String?,
    sharedAccounts: (json['sharedAccounts'] as List?)?.cast<String>().toSet(),
    sharedCategories: {...?json['sharedCategories'] as List?},
    expiredSeen: json['expiredSeen'] as int? ?? 0,
  );
}

/// Keeps [MailboxConfig] in the secure storage, so the keys do not travel in the
/// backups, the exports or the synchronization. Deleting the data of the app
/// also deletes it.
class MailboxStore {
  MailboxStore._();
  static final instance = MailboxStore._();

  static const _key = 'ai_mailbox';

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  Future<MailboxConfig?> load() async {
    final saved = await _storage.read(key: _key);
    if (saved == null) return null;
    return MailboxConfig.fromJson(jsonDecode(saved) as Map<String, dynamic>);
  }

  Future<void> save(MailboxConfig config) =>
      _storage.write(key: _key, value: jsonEncode(config.toJson()));

  Future<void> clear() => _storage.delete(key: _key);
}
