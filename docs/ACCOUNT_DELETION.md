**Account Deletion**

Nitido is an open-source personal finance Android app (AGPL-3.0) developed by Ramses Briceño. This page explains how to delete your account and what happens to your data, in compliance with Google Play Data Safety requirements.

**How to Delete Your Account**

*From within the app (recommended)*

1. Open Nitido on your Android device.
2. Go to the **More** tab (Más).
3. In the **Data** section (Datos), tap **Delete account** (Eliminar cuenta). It is only shown while you are signed in.
4. Confirm the action, and choose your Google account again to prove that it is yours.

The deletion is processed immediately and removes your data from Firebase services. If something fails, for example without a connection, the app tells you, and you can try it again.

If you use Nitido in other devices with the same account, they keep their own local copy: delete it there too.

*If you cannot access the app*

If you have uninstalled Nitido, lost access to your device, or cannot complete the in-app flow for any reason, you can request manual deletion by email:

- **Email**: ramsesdb.dev@gmail.com
- **Subject**: `Account Deletion Request - Nitido`
- **Include**: the email address you used to sign in to Nitido.

We will verify the request and process the deletion within **30 days**, then reply to confirm.

**What Data Is Deleted**

When your account is deleted, the following are permanently removed:

- Everything that was synchronized with **Firebase Firestore**: transactions, categories, accounts, budgets, goals, debts, exchange rates, preferences and your profile photo.
- Your authentication record (email, display name) in **Firebase Authentication**.
- Device-specific identifiers used to correlate your data across Firebase services.

**What Data Is Retained**

The following datasets may be retained after account deletion, but cannot be linked back to your identity:

- **Firebase Analytics**: aggregate, anonymized usage metrics retained for up to **14 months** for app improvement (Firebase Analytics default retention).
- **Firebase Crashlytics**: crash reports retained for up to **90 days** for debugging purposes.
- **Server logs / rate-limit metadata** for the Nexus AI Gateway (`api.ramsesdb.tech`): retained up to **30 days** for abuse prevention. No transaction text is logged.

These retained datasets are anonymized and contain no personal identifiers tying them back to you.

**Local Data on Your Device**

If you delete your account but keep the app installed, the local SQLite database on your device (containing your transactions, categories, etc.) **remains on your device** until you:

- Tap **Delete my data** (Eliminar mis datos) in **More → Data**, or
- Uninstall the app, or
- Clear app data manually via **Android Settings → Apps → Nitido → Storage → Clear data**.

Receipt images are only stored on your device. The rest of the local data is synchronized while you are signed in; without a session, it never leaves your device.

**Contact**

For questions about account deletion or data privacy:

- **Developer**: Ramses Briceño
- **Email**: ramsesdb.dev@gmail.com
- **Repository**: https://github.com/Ramsesdb/Nitido
- **Privacy Policy**: [PRIVACY_POLICY.md](./PRIVACY_POLICY.md)

This document is effective as of 2026-05-05.
