# Data Safety — Nitido

Last updated: 2026-12-26

The full description of what leaves the phone is in [PRIVACY_POLICY.md](PRIVACY_POLICY.md).

## Personal Data Collected

| Data Type | Purpose | Collection | Optional | Encrypted in transit | Encrypted at rest |
|---|---|---|---|---|---|
| Financial data | App functionality (manual entry + auto-import) | Local-first. With a session, always synchronized with the user's space in the developer's Firestore | Yes (signing in is optional; without a session, the AI or "Connect with Claude", nothing of it is sent) | Yes (HTTPS) | Yes (Firestore-managed, not end-to-end) |
| Name, email, photo of the Google account | Authentication | Firebase Auth | Yes (only needed to sync) | Yes | Yes |
| Profile photo | Shown in the app | With a session, uploaded to the user's space in Firestore | Yes (the user picks it) | Yes | Yes |
| Images of receipts and bank statements | Reading them with the AI | Sent to the provider the user chose, only for the images the user picks, with the AI on | Yes | Yes | Depends on the provider |
| Crash reports (error, phone model, versions, installation ID) | App stability | Firebase Crashlytics, release builds only | Yes (switch in General Settings, on by default) | Yes | Yes |
| Bank SMS | Auto-import from banking SMS | Read from the notifications of the messages app, only from known bank numbers. No SMS permission is requested | Yes (the user turns it on) | Not sent, unless the user turns on the AI (HTTPS) | App-private storage, not encrypted by the app |
| Bank notifications | Auto-import from banking notifications | NotificationListenerService granted by the user, only the apps of the chosen banks | Yes (the user turns it on in the system settings) | Not sent, unless the user turns on the AI (HTTPS) | App-private storage, not encrypted by the app |
| Audio | Voice input | RECORD_AUDIO granted by the user. The speech recognition of the phone transcribes it, and may use its provider's servers | Yes (button) | Handled by the system recognizer | Not stored by the app |
| Data of the AI features | AI (see below) | Sent to the provider the user chose, with the user's own key | Yes (off by default) | Yes | Depends on the provider |
| Names of accounts and categories | "Connect with Claude" | Sent to a server that the user deploys in their own Cloudflare account | Yes | Yes | Cloudflare-managed |

### Text of the bank notifications and SMS

- It waits in a private queue on the phone until the app reads it. Without opening the app, it does not expire.
- The text of a detected movement is stored in the local database for the review. It is deleted the first time that the app is opened 30 days or more after the capture, once the user has confirmed or rejected the movement.
- It is included in the backup files.
- Texts that only give a password or a one-time code are discarded before being stored, and the codes of the others are masked. Texts that mention passwords or codes are never sent to the AI. The detection is automatic.

## Data NOT Collected

- Location (no GPS; no location permission)
- Contacts
- Calendar
- Photos/media, except the ones that the user picks: receipt images stay on the device (they are sent to the AI only if the user uses the receipt reading), bank statement images are sent to the AI when the user imports one, and the profile photo is synchronized
- Health data
- Browsing history
- Social profiles
- App usage analytics (Firebase Analytics was removed)
- Advertising ID

## Data Processing for AI Features

All AI features are off until the user turns them on and adds an API key. Turning the AI on also turns on receipt reading and voice input. Depending on the feature, the provider receives: the text of a bank notification (of the banks without a parser that the user chooses, and the Banco de Venezuela ones that are not understood), the data of a movement to categorize, the names of accounts and categories, the results of the queries that the chat makes (balances, movements, budgets, statistics), spending totals by category, a receipt or statement image, or the text of a voice input.

Providers, chosen by the user:

- **Nexus AI** (`api.ramsesdb.tech`, or another `https` address that the user types): a gateway run by the app developer, which passes each request to a third-party model provider.
- **OpenAI, Anthropic or Google Gemini**: direct connection. The app developer has no access to these requests.

The retention of the data is set by the provider and its policy.

## Third-Party Services

| Service | Purpose | Privacy Policy |
|---|---|---|
| Firebase (Google) | Auth, Firestore, Crashlytics | https://firebase.google.com/support/privacy |
| Google ML Kit | Reading receipts on the phone | https://developers.google.com/ml-kit/terms |
| Nexus AI Gateway | AI features (if chosen) | Run by the app developer |
| OpenAI / Anthropic / Gemini | AI features (if chosen) | The provider's policy |
| Binance | Import of the user's history, with the user's API key | Binance's policy |
| dolarapi.com / frankfurter.dev | Exchange rates (no user data) | Their policies |
| Google Fonts | Fonts of the app | https://developers.google.com/fonts/faq/privacy |
| Cloudflare | "Connect with Claude", in the user's own account | https://www.cloudflare.com/privacypolicy/ |

## Data Sales

- We do **NOT** sell user data to third parties.
- We do **NOT** share user data with advertisers.

## Data Security

- Data in transit: HTTPS (TLS), also to a server address that the user types.
- Data at rest: Firestore-managed encryption, not end-to-end: the developer, as the owner of the Firebase project, can technically access the synchronized data. The local database is in app-private storage.
- API keys (AI and Binance), the PIN and the keys of the Claude connection: encrypted locally with `FlutterSecureStorage`, never synchronized or included in backups. Older versions uploaded some keys; they are deleted from Firestore the next time that the device synchronizes.
- Backups and exports are **not encrypted**. Automatic backups are off by default and go to a folder that the user chooses.
- Android backup: disabled (`android:allowBackup="false"`).

## User Rights

- **Export**: More → Data → Export your data (CSV or full ZIP backup).
- **Delete account**: More → Data → Delete account (deletes the Firestore data and the account; shown while signed in).
- **Delete data**: More → Data → Delete my data (deletes everything from the device and, if the user chooses it, from Firestore). Exported and backup files stay where the user saved them.

## Play Store Data Safety Form Reference

When filling the Data Safety form in Google Play Console:

| Question | Answer |
|---|---|
| Financial info | Collected, optional (with a session, the AI or "Connect with Claude"), encrypted in transit |
| Personal info (name, email) | Collected, optional (with a session), encrypted in transit |
| App activity (analytics) | Not collected |
| App info and performance (crash logs, diagnostics) | Collected, optional (can be turned off) |
| Photos | Collected, optional (profile photo; images of receipts and bank statements if read with AI) |
| Device or other IDs | Collected (installation ID of Firebase) |
| SMS | No SMS permission. Bank SMS are read from notifications and stored on the device; shared with the AI provider only if the user turns it on; the resulting movements are synchronized with a session |
| Notifications | Bank notifications are stored on the device; shared with the AI provider only if the user turns it on; the resulting movements are synchronized with a session |
| Audio | Optional, ephemeral (the speech recognition of the phone) |
| Data shared with third parties | With the AI provider or server that the user chooses, at their request. Firebase works as a service provider |
| Data can be deleted | Yes (in the app, and by email) |
| Encryption in transit | Yes |
