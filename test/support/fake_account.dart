import 'package:nitido/app/auth/session_account.dart';

import 'memory_cloud.dart';

/// Signs in to a [Device] without Google or Firebase.
class FakeAccount implements SessionAccount {
  FakeAccount(this.device);

  final Device device;

  /// Who is chosen, or `null` if the user cancels it.
  String? chosen = 'me';

  Object? verificationError;
  Object? deletionError;
  bool isDeleted = false;

  @override
  Future<SessionUser?> signIn() async {
    final uid = chosen;
    if (uid == null) return null;

    device.uid = uid;
    return (uid: uid, email: '$uid@example.com', name: "Ana O'Neil");
  }

  @override
  Future<bool> reauthenticate() async {
    if (verificationError case final error?) throw error;
    return chosen != null;
  }

  @override
  Future<void> delete() async {
    if (deletionError case final error?) throw error;
    isDeleted = true;
    device.uid = null;
  }

  @override
  Future<void> forget() async {}
}
