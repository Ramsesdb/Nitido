import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:nitido/core/utils/logger.dart';

typedef SessionUser = ({String uid, String? email, String? name});

/// The account that the user signs in with.
abstract interface class SessionAccount {
  /// Returns `null` if the user cancels it.
  Future<SessionUser?> signIn();

  /// Asks the user to prove that the account is theirs. Returns `false` if the
  /// user cancels it, and throws if it is another account.
  Future<bool> reauthenticate();

  /// Deletes the account forever. It needs [reauthenticate] before.
  Future<void> delete();

  /// Forgets the chosen account, so the next [signIn] asks for it again.
  Future<void> forget();
}

class GoogleAccount implements SessionAccount {
  const GoogleAccount();

  static Future<AuthCredential?> _askForAccount() async {
    final user = await GoogleSignIn().signIn();
    if (user == null) return null;

    return GoogleAuthProvider.credential(
      idToken: (await user.authentication).idToken,
    );
  }

  @override
  Future<SessionUser?> signIn() async {
    final credential = await _askForAccount();
    if (credential == null) return null;

    final user = (await FirebaseAuth.instance.signInWithCredential(
      credential,
    )).user!;

    return (uid: user.uid, email: user.email, name: user.displayName);
  }

  @override
  Future<bool> reauthenticate() async {
    await forget();

    final credential = await _askForAccount();
    if (credential == null) return false;

    await FirebaseAuth.instance.currentUser!.reauthenticateWithCredential(
      credential,
    );
    return true;
  }

  @override
  Future<void> delete() async {
    await FirebaseAuth.instance.currentUser!.delete();
    await forget();
  }

  @override
  Future<void> forget() async {
    try {
      await GoogleSignIn().signOut();
    } catch (e) {
      Logger.printDebug('Can not sign out of Google: $e');
    }
  }
}
