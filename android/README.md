# Nitido Android App

This folder contains the Android-specific code and configuration for the app. Follow these instructions to build and run the Android version of the app.

## Building for android

### Flavors

The app has two Android flavors, `foss` and `play`, which build the same app today. Every build
command needs `--flavor`.

### Firebase

`android/app/google-services.json` is the configuration of your own Firebase project and is not in
the repository. It is optional: without it the app builds and works offline, with no account, no
sync and no crash reports.

### Signing keys (release builds)

Add two files inside `android/keys`:

- A `key.jks` with the key for the app
- A `key.properties` with the information about this key

This last file, should have the following format:

```
storePassword=<your-store-password>
keyPassword=<your-key-password>
keyAlias=<your-key-alias>
storeFile=../keys/key.jks
```

`android/key.properties` is also read, if there is no `android/keys/key.properties`.

### Build the apk

```
flutter build apk --release --flavor play --split-per-abi --target-platform android-arm64
```

The APK is in `build/app/outputs/flutter-apk/app-play-arm64-v8a-release.apk`. To install it in a
connected device:

```
adb install -r build/app/outputs/flutter-apk/app-play-arm64-v8a-release.apk
```

### Build the app bundle

```
flutter build appbundle --release --flavor play
```
