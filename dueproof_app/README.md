# DueProof Android

DueProof is an offline-first due collector for Indian shopkeepers and coaching
owners. Customer records, bills, reminders, settings, and backups stay on the
owner's Android device.

## Features

- Hindi, Marathi, and English first-run language selection
- SQLite customer and reminder database
- 1-week, 1-day, 1-hour, and due-date local notifications
- Bill photo or gallery selection with offline ML Kit text suggestions
- WhatsApp reminder preview and optional UPI QR sharing
- Full and partial payments
- Five-second Undo after marking a bill paid
- Automatic reminder cancellation after payment
- Local JSON backup and restore
- Free 5-active-bill limit and Google Play Billing Business Pro hook
- Free bill-to-PDF sharing

## Privacy

DueProof has no application cloud database. Names, phone numbers, amounts,
images, settings, and backups are stored locally. The app only opens external
WhatsApp or file-sharing actions when the owner chooses to send or export
something.

## Setup

```bash
cd dueproof_app
flutter pub get
flutter run
```

Requirements:

- Flutter 3.38 or newer
- Android SDK Platform 35
- Android device or emulator with Google Play Services for Play Billing

## Google Play Billing

Create the monthly subscription product
`dueproof_business_pro_monthly` in Google Play Console. Configure it as a base
plan before testing with a Play Billing tester account.

## Android release build

Create a private upload keystore outside source control:

```bash
keytool -genkey -v \
  -keystore ~/dueproof-upload.jks \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -alias dueproof
```

Create `android/key.properties`:

```properties
storePassword=<password>
keyPassword=<password>
keyAlias=dueproof
storeFile=/absolute/path/to/dueproof-upload.jks
```

Build:

```bash
flutter build appbundle --release
```

The Play Store upload bundle is written to:

```text
build/app/outputs/bundle/release/app-release.aab
```
