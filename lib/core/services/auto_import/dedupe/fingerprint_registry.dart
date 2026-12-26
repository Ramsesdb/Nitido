import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notif_fingerprint.dart';

/// Immutable snapshot of a previously observed notification.
@immutable
class SeenFingerprint {
  /// Full stable key (package + nativeId + postTime + contentHash).
  final String stable;

  /// Weaker key (package + contentHash) used to detect the same text in another
  /// notification.
  final String contentOnly;

  final DateTime firstSeen;
  final DateTime lastSeen;
  final int occurrences;

  const SeenFingerprint({
    required this.stable,
    required this.contentOnly,
    required this.firstSeen,
    required this.lastSeen,
    required this.occurrences,
  });

  /// When Android posted the notification. It is a part of [stable].
  int get postTimeMs {
    final parts = stable.split('|');
    return parts.length < 3 ? 0 : int.tryParse(parts[parts.length - 2]) ?? 0;
  }

  SeenFingerprint copyWith({
    String? stable,
    String? contentOnly,
    DateTime? firstSeen,
    DateTime? lastSeen,
    int? occurrences,
  }) {
    return SeenFingerprint(
      stable: stable ?? this.stable,
      contentOnly: contentOnly ?? this.contentOnly,
      firstSeen: firstSeen ?? this.firstSeen,
      lastSeen: lastSeen ?? this.lastSeen,
      occurrences: occurrences ?? this.occurrences,
    );
  }

  Map<String, dynamic> toJson() => {
    'stable': stable,
    'contentOnly': contentOnly,
    'firstSeen': firstSeen.toIso8601String(),
    'lastSeen': lastSeen.toIso8601String(),
    'occurrences': occurrences,
  };

  static SeenFingerprint? fromJson(Map<String, dynamic> json) {
    try {
      return SeenFingerprint(
        stable: json['stable'] as String? ?? '',
        contentOnly: json['contentOnly'] as String? ?? '',
        firstSeen: DateTime.parse(
          json['firstSeen'] as String? ?? DateTime.now().toIso8601String(),
        ),
        lastSeen: DateTime.parse(
          json['lastSeen'] as String? ?? DateTime.now().toIso8601String(),
        ),
        occurrences: (json['occurrences'] as num?)?.toInt() ?? 1,
      );
    } catch (e) {
      return null;
    }
  }
}

/// Persistent registry of recently seen [NotifFingerprint]s.
///
/// Backed by [SharedPreferences] — a single JSON array under [_prefsKey].
/// Keeps an in-memory map mirroring the persisted state so that [lookup]
/// is O(1) for the hot path of every inbound notification.
///
/// Not concurrency-safe across isolates: auto-import only runs in the main one.
class FingerprintRegistry {
  static const String _prefsKey = 'capture_fingerprint_registry_v1';
  static const int _softCap = 500;

  static final FingerprintRegistry instance = FingerprintRegistry._();

  FingerprintRegistry._();

  /// Indexed by `stable` — newest wins on collision.
  final Map<String, SeenFingerprint> _byStable = {};

  /// Mutex-lite — we only have one writer at a time on the capture hot path.
  Future<void>? _pendingPersist;

  Future<void>? _hydration;

  /// Ensure the in-memory cache is loaded from disk. Safe to call multiple
  /// times: all the callers wait for the same load.
  Future<void> hydrate() => _hydration ??= _load();

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is! List) return;
      for (final entry in decoded) {
        if (entry is! Map) continue;
        final parsed = SeenFingerprint.fromJson(
          entry.map((k, v) => MapEntry(k.toString(), v)),
        );
        if (parsed != null && parsed.stable.isNotEmpty) {
          _byStable[parsed.stable] = parsed;
        }
      }
    } catch (e) {
      debugPrint('FingerprintRegistry: hydrate error: $e');
    }
  }

  /// The very same notification, however long ago it was read.
  Future<SeenFingerprint?> lookup(NotifFingerprint fp) async {
    await hydrate();
    return _byStable[fp.stable];
  }

  /// Whether there was another notification with the same text, posted less than
  /// a day before or after this one. When they were read does not matter: many
  /// can be read together after a few days.
  Future<bool> hasSameContent(NotifFingerprint fp) async {
    await hydrate();
    return _byStable.values.any(
      (seen) =>
          seen.contentOnly == fp.contentOnly &&
          ((fp.postTimeMs ?? 0) - seen.postTimeMs).abs() <=
              const Duration(days: 1).inMilliseconds,
    );
  }

  /// Upsert a fingerprint.
  ///
  /// Idempotent — calling with the same [fp] twice only bumps `lastSeen`
  /// and `occurrences`.
  Future<void> markSeen(NotifFingerprint fp) async {
    await hydrate();
    final now = DateTime.now();
    final existing = _byStable[fp.stable];

    final SeenFingerprint upserted;
    if (existing == null) {
      upserted = SeenFingerprint(
        stable: fp.stable,
        contentOnly: fp.contentOnly,
        firstSeen: now,
        lastSeen: now,
        occurrences: 1,
      );
    } else {
      upserted = existing.copyWith(
        lastSeen: now,
        occurrences: existing.occurrences + 1,
      );
    }

    _byStable[upserted.stable] = upserted;
    _enforceSoftCap();
    _schedulePersist();
  }

  /// Drop entries whose `lastSeen` is older than [age]. Called when the
  /// app starts, to keep the on-disk payload bounded.
  Future<void> pruneOlderThan(Duration age) async {
    await hydrate();
    final cutoff = DateTime.now().subtract(age);
    final before = _byStable.length;
    _byStable.removeWhere((_, v) => v.lastSeen.isBefore(cutoff));
    final after = _byStable.length;
    if (before != after) {
      _schedulePersist();
      debugPrint(
        'FingerprintRegistry: pruned ${before - after} entries older than $age',
      );
    }
  }

  /// Testing / diagnostics helper: snapshot of the current cache.
  @visibleForTesting
  List<SeenFingerprint> debugEntries() => List.unmodifiable(_byStable.values);

  /// Reset the in-memory + persisted state.
  Future<void> clear() async {
    _byStable.clear();
    _hydration = Future.value();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefsKey);
    } catch (_) {}
  }

  void _enforceSoftCap() {
    if (_byStable.length <= _softCap) return;
    // Drop the oldest-by-lastSeen entries until we're back at the cap.
    final sorted = _byStable.values.toList()
      ..sort((a, b) => a.lastSeen.compareTo(b.lastSeen));
    final toRemove = _byStable.length - _softCap;
    for (int i = 0; i < toRemove; i++) {
      _byStable.remove(sorted[i].stable);
    }
  }

  void _schedulePersist() {
    // Coalesce bursts of writes.
    _pendingPersist ??= Future<void>.microtask(() async {
      try {
        await _persist();
      } finally {
        _pendingPersist = null;
      }
    });
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final snapshot = _byStable.values.map((e) => e.toJson()).toList();
      await prefs.setString(_prefsKey, jsonEncode(snapshot));
    } catch (e) {
      debugPrint('FingerprintRegistry: persist error: $e');
    }
  }
}
