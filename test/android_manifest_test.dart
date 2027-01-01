import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

String _read(String path) => File(
  path,
).readAsStringSync().replaceAll(RegExp(r'<!--.*?-->', dotAll: true), '');

({Set<String> declared, Set<String> removed}) _permissions(String path) {
  final declared = <String>{};
  final removed = <String>{};
  for (final match in RegExp(
    r'<uses-permission(-sdk-23)?\b[^>]*>',
    dotAll: true,
  ).allMatches(_read(path))) {
    final tag = match[0]!;
    final name = RegExp(r'android:name="([^"]+)"').firstMatch(tag)![1]!;
    (tag.contains('tools:node="remove"') ? removed : declared).add(name);
  }
  return (declared: declared, removed: removed);
}

/// What ends up in the APK: Gradle adds the manifests of the plugins to ours.
void main() {
  const path = 'android/app/src/main/AndroidManifest.xml';
  final manifest = _read(path);

  test('the app only has the permissions that it uses', () {
    final plugins =
        jsonDecode(File('.flutter-plugins-dependencies').readAsStringSync())
            as Map<String, dynamic>;
    final permissions = _permissions(path);
    final merged = {...permissions.declared};
    for (final plugin
        in ((plugins['plugins'] as Map)['android'] as List).cast<Map>()) {
      if (plugin['dev_dependency'] == true) continue;
      final file = '${plugin['path']}/android/src/main/AndroidManifest.xml';
      if (!File(file).existsSync()) continue;
      merged.addAll(_permissions(file).declared);
    }

    expect(merged.difference(permissions.removed), {
      'android.permission.CAMERA',
      'android.permission.INTERNET',
      'android.permission.POST_NOTIFICATIONS',
      'android.permission.RECEIVE_BOOT_COMPLETED',
      'android.permission.RECORD_AUDIO',
      'android.permission.USE_BIOMETRIC',
      'android.permission.USE_FINGERPRINT',
      'android.permission.VIBRATE',
    });
    // No flavor adds anything else
    expect(
      Directory('android/app/src')
          .listSync()
          .map((e) => p.basename(e.path))
          .where((name) => name != 'main' && name != 'test')
          .where(
            (name) =>
                File('android/app/src/$name/AndroidManifest.xml').existsSync(),
          )
          .toSet(),
      {'debug', 'profile'},
    );
  });

  test('only the system can use the listener, and nothing else is running', () {
    final services = RegExp(
      r'<service\b.*?</service>',
      dotAll: true,
    ).allMatches(manifest).map((m) => m[0]!).toList();

    expect(services, hasLength(1));
    expect(
      services.single,
      contains('android:name=".BankNotificationListener"'),
    );
    expect(services.single, contains('BIND_NOTIFICATION_LISTENER_SERVICE'));
    expect(services.single, contains('android:exported="false"'));
    expect(manifest, isNot(contains('android:process')));
  });

  test('the only receivers are the ones of the reminders, for the system', () {
    final receivers = RegExp(
      r'<receiver\b[^>]*/>|<receiver\b.*?</receiver>',
      dotAll: true,
    ).allMatches(manifest).map((m) => m[0]!).toList();
    const plugin = 'com.dexterous.flutterlocalnotifications';

    expect(receivers, hasLength(2));
    expect(
      receivers.map(
        (r) => RegExp(r'<receiver\s+android:name="([^"]+)"').firstMatch(r)![1],
      ),
      [
        '$plugin.ScheduledNotificationReceiver',
        '$plugin.ScheduledNotificationBootReceiver',
      ],
    );
    expect(receivers, everyElement(contains('android:exported="false"')));
    // The first one only gets the alarms of the app
    expect(receivers.first, isNot(contains('<intent-filter')));
    expect(
      RegExp(
        r'<action\s+android:name="([^"]+)"',
      ).allMatches(receivers.last).map((m) => m[1]),
      [
        'android.intent.action.BOOT_COMPLETED',
        'android.intent.action.MY_PACKAGE_REPLACED',
        'android.intent.action.QUICKBOOT_POWERON',
      ],
    );
  });

  test('the native code does not send the texts to other apps', () {
    final code = Directory('android/app/src/main/kotlin')
        .listSync(recursive: true)
        .whereType<File>()
        .map((f) => f.readAsStringSync())
        .join();
    expect(code, isNot(contains('sendBroadcast')));
    expect(code, isNot(contains('registerReceiver')));
  });
}
