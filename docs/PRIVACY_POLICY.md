**Privacy Policy**

Nitido is an open-source personal finance app (AGPL-3.0). This SERVICE is provided at no cost and is intended for use as is.

This page describes our policies regarding the collection, use, and disclosure of Personal Information for anyone who uses our Service.

If you choose to use our Service, you agree to the collection and use of information as described in this policy. We will not use or share your information with anyone except as described herein.

The terms used in this Privacy Policy have the same meanings as in our Terms and Conditions.

**In Short**

- Without signing in, turning on the AI or connecting Claude, your financial data stays on your phone. If the app fails, it sends an error report, which you can turn off.
- If you sign in, it is synchronized with your account in Firebase (Google), in the developer's project.
- The AI features are off until you turn them on and add an API key of your own. Then, what each one needs goes to the provider that you chose.
- No ads, no analytics. We do not sell your data.

**Information We Collect**

- **Account information** (name, email and photo of your Google account): only if you sign in, which is optional. Used by Firebase Authentication; your email is also kept in the app.
- **Financial data**: movements, accounts, the balances that you correct, categories, tags, budgets, goals, debts, exchange rates, saved filters, preferences and your profile photo. They are stored on your phone. If you sign in, they are synchronized with a space for your account in Firebase Firestore, in the developer's project; there is no switch to sign in without synchronizing. The rules of the database only let the app reach the space of the account that is signed in, but the developer, as the owner of the project, can technically read what is there: it is not end-to-end encrypted. Receipt images, pending notifications, API keys, the PIN and backup files are never synchronized (what the AI features send is listed below).
- **Notifications**: only read if you turn on auto-import and give Nitido access to notifications in Android. Android delivers the notifications of every app, but Nitido only looks at the text of those from the banks you choose, and ignores the rest. To suggest your banks, the app checks on the phone which of the supported bank apps are installed.
- **SMS messages**: Nitido does not ask for any SMS permission. If you turn on "Bank SMS", it reads the messages of the supported banks from the notifications of your messages app, and ignores the ones from anybody else.
- **Text of the bank messages**: it waits in private storage on your phone until Nitido reads it. If it is a movement, the original text is kept in the app's database so that you can review it, and it is deleted when the app is opened 30 days or more after it was captured, once you have confirmed or rejected the movement. Until you decide, it stays. It is not synchronized, but it is part of the backup files. Texts that only give a password or a one-time code are discarded, and the codes that come with a movement are masked. This detection is automatic and may miss an unusual format.
- **Photos that you choose**: receipt images are kept only on your phone (and in your backups), and reading them with the AI also sends them to your AI provider. Your profile photo is also synchronized if you sign in.
- **Audio**: only recorded while you use voice input. Nitido does not keep it. The speech recognition of your phone turns it into text, and depending on your phone it may send the audio to its provider (for example, Google). The text then goes to your AI provider.
- **Crash reports**: if the app fails, the release version sends the error and information about your phone (model, Android version, app version and an installation identifier) to Firebase Crashlytics. Before sending it, the app tries to remove your data from the error. You can turn it off in More → General Settings → Send crash reports.

The app does not use Firebase Analytics. Older versions did: what they collected expires with Google's retention periods.

**AI Features**

The AI features are off until you turn them on, and nothing is sent without an API key that you add. You choose the provider: Nexus AI (the developer's gateway, `api.ramsesdb.tech`, which passes each request to a third-party model provider, or another `https` address that you type), OpenAI, Anthropic or Google Gemini. Their privacy policies apply.

Once the AI is on, reading receipts and voice input start on, and the rest start off. Each feature has its own switch, except reading bank statements, which only needs the AI to be on:

- **Read other banks with AI** (in the auto-import settings): the text of the notifications of the banks without their own parser that you choose one by one, and of the Banco de Venezuela ones that its parser does not understand. Only texts that talk about money, and not those that mention passwords or codes.
- **Category suggestions**: the amount, currency, counterparty, sender and text of the movement, and the names of your categories. Not for texts that mention passwords or codes.
- **Chat**: what you write; the names and currencies of your accounts and categories; and what the assistant asks for to answer you (balances, movements with their titles and notes, budgets and statistics).
- **Spending insights**: the totals of the categories that changed the most, the currency and the dates.
- **Receipts**: the image and the text that Google ML Kit reads from it on your phone.
- **Bank statements**: the images of the statement, or of the pages of its PDF.
- **Voice input**: the text of what you said, the names and currencies of your accounts and the names of your categories.

The accounts hidden by Hidden Mode, and what is saved in them, are not sent while it is locked, and the chat starts over when it locks. A bank message is read before the app knows its account: **Read other banks with AI** can send the text of one of a hidden account, and so can **Category suggestions** when the app does not assign it to that account. Budget predictions are computed on your phone. Google ML Kit reads the text on the phone; Google may collect usage data of that library, not your images.

**Your Other AIs**

- **Paste from AI** reads your clipboard only when you tap it.
- **Instructions for my AI** and **Copy summary for my AI** put text in your clipboard. The instructions have the names and currencies of your accounts (without emails or numbers) and the names of your categories. The summary has the income, expenses, transfers and balance of each account that you choose, and the totals by category, without payees or notes. What you paste into another app follows the policy of that app.
- **Connect with Claude** is optional and uses a small server that you deploy in your own Cloudflare account (the [`connector`](../connector/README.md) folder). Nitido sends it only the names and currencies of the accounts and the categories that you choose to share, never your balances or movements. Claude sees that list and proposes movements, which Nitido collects and you confirm. The proposals not collected are deleted after 30 days, the list 30 days after the last time the app sent it, and Cloudflare may keep a recovery history for up to 30 days. Saving accounts are not shared while Hidden Mode is on. "Disconnect" erases what is in your server.

**Copies of Your Data**

Exporting (CSV or a full ZIP backup) and the automatic backups (off until you turn them on) write files where you choose. They are **not encrypted**, and the ZIP ones have all your data and receipt photos, including the hidden accounts. Protect the folder that you pick, specially if another app synchronizes it with a cloud. Android's own backup of the app is disabled.

**Other Connections**

- Exchange rates: `ve.dolarapi.com` and `api.frankfurter.dev`. They receive the currencies and dates that are asked for, not your data.
- Binance, if you add your API key: the app reads your Binance history directly from Binance.
- Google Fonts: the app downloads its fonts from Google.
- The links that you open (for example, GitHub).

**Third-Party Services**

- [Firebase (Google)](https://firebase.google.com/support/privacy): Authentication, Firestore and Crashlytics
- [Google Play Services](https://www.google.com/policies/privacy/) and ML Kit
- The AI provider that you choose, and Cloudflare if you connect Claude

**Data We Do NOT Collect**

- Location (no GPS; no location permission)
- Contacts
- Calendar
- Photos or media files other than the ones that you choose
- Health data
- Browsing history
- Social profiles

**Data Sales**

We do NOT sell user data to third parties. We do NOT share user data with advertisers.

**Data Security**

- Data in transit: encrypted via HTTPS (TLS), also to a server address that you type: the app refuses one without it.
- Data at rest: Firestore-managed encryption, which is not end-to-end (see above); the local database is in app-private storage, not encrypted by the app.
- API keys, the PIN and the keys of the Claude connection: encrypted on your phone with `FlutterSecureStorage`, and never synchronized or included in backups; each key only goes to its own service. Older versions could upload some keys; they are deleted from the cloud the next time that your device synchronizes.
- Private Mode blurs the amounts, Hidden Mode hides the saving accounts behind a PIN, and the app lock asks for your fingerprint or the phone's PIN.

**Your Rights**

- **Export your data**: More → Data → Export your data (CSV, or a full ZIP backup).
- **Delete your account**: More → Data → Delete account, while signed in. It deletes your data in Firestore and the account. See [ACCOUNT_DELETION.md](ACCOUNT_DELETION.md).
- **Delete your data**: More → Data → Delete my data. It removes everything from the phone and, if you choose it, from Firestore. The files that you exported or backed up stay where you put them.

**Children's Privacy**

This Service does not address anyone under the age of 13. We do not knowingly collect personally identifiable information from children under 13. If discovered, such data is immediately deleted.

**Changes to This Privacy Policy**

We may update this Privacy Policy from time to time. Changes are posted on this page. This policy is effective as of 2026-12-26.

**Contact Us**

For questions about this Privacy Policy: ramsesdb.dev@gmail.com.
