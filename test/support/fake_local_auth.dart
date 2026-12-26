import 'package:flutter/services.dart';
// ignore: depend_on_referenced_packages
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';

/// The authentication of a phone, that behaves like the plugin of Android.
class FakeLocalAuth extends LocalAuthPlatform {
  FakeLocalAuth({this.isSecure = true, this.hasReader = true});

  /// Whether it has a screen lock
  bool isSecure;

  /// Whether it has a fingerprint reader, even if it is not in use
  bool hasReader;

  /// Whether the user passes the authentication
  bool answer = true;

  /// Called while the system asks the user
  void Function()? onPrompt;

  int prompts = 0;

  @override
  Future<bool> isDeviceSupported() async => isSecure;

  @override
  Future<bool> deviceSupportsBiometrics() async => hasReader;

  @override
  Future<List<BiometricType>> getEnrolledBiometrics() async => [];

  @override
  Future<bool> stopAuthentication() async => true;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    required Iterable<AuthMessages> authMessages,
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async {
    prompts++;
    if (!isSecure) throw PlatformException(code: 'NotAvailable');
    onPrompt?.call();
    return answer;
  }
}
