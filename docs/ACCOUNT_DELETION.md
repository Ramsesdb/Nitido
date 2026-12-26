**Account Deletion**

Nitido is an open-source personal finance Android app (AGPL-3.0) developed by Ramses Briceño. This page explains how to delete your account and what happens to your data, in compliance with Google Play Data Safety requirements.

**How to Delete Your Account**

*From within the app (recommended)*

1. Open Nitido on your Android device.
2. Go to the **More** tab (Más).
3. In the **Data** section (Datos), tap **Delete account** (Eliminar cuenta). It is only shown while you are signed in.
4. Confirm the action, and choose your Google account again to prove that it is yours.

The deletion is processed immediately and removes your data from Firestore and your account from Firebase Authentication. If something fails, for example without a connection, the app tells you, and you can try it again.

If you use Nitido in other devices with the same account, they keep their own local copy: delete it there too.

*If you cannot access the app*

If you have uninstalled Nitido, lost access to your device, or cannot complete the in-app flow for any reason, you can request manual deletion by email:

- **Email**: ramsesdb.dev@gmail.com
- **Subject**: `Account Deletion Request - Nitido`
- **Include**: the email address you used to sign in to Nitido.

We will verify the request and process the deletion within **30 days**, then reply to confirm.

**What Data Is Deleted**

When your account is deleted, the following are permanently removed:

- Everything that was synchronized with **Firebase Firestore**: transactions, categories, accounts, tags, budgets, goals, debts, exchange rates, saved filters, preferences and your profile photo, and the API keys that older versions uploaded.
- Your authentication record (name, email, photo) in **Firebase Authentication**.

**What Data Is Retained**

The following data is not linked to your account, and deleting it does not remove it:

- **Firebase Crashlytics**: crash reports, retained for up to **90 days** (you can turn them off in More → General Settings).
- **Firebase Analytics**: only used by older versions of the app; what they collected expires with Google's retention (up to **14 months**).
- **AI providers**: the requests that you sent to them are retained as their policies say.
- **Connect with Claude**: the server is in your own Cloudflare account. Press **Disconnect** in Nitido (Delete my data also tries to erase it; what is left expires in 30 days) or delete the Worker in Cloudflare.
- **Backups and exported files**: they stay where you saved them.

**Local Data on Your Device**

If you delete your account but keep the app installed, the local SQLite database on your device (containing your transactions, categories, etc.) **remains on your device** until you:

- Tap **Delete my data** (Eliminar mis datos) in **More → Data**, or
- Uninstall the app, or
- Clear app data manually via **Android Settings → Apps → Nitido → Storage → Clear data**.

Receipt images are only stored on your device. Without a session, your data is not synchronized.

**Contact**

For questions about account deletion or data privacy:

- **Developer**: Ramses Briceño
- **Email**: ramsesdb.dev@gmail.com
- **Repository**: https://github.com/Ramsesdb/Nitido
- **Privacy Policy**: [PRIVACY_POLICY.md](./PRIVACY_POLICY.md)

This document is effective as of 2026-12-26.
