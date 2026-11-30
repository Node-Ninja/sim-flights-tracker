# Releasing

1. Bump `version:` in pubspec.yaml (build number above the one live on Play).
2. Connect a phone over adb and run `tool/release_check.sh`. It must print
   `PASS` before the bundle is uploaded. It runs analyze and the tests,
   installs and cold-starts a real release build on the phone (fails on
   errors, a crash, a hang on the splash screen, or Home not going live),
   then builds the Play bundle and checks it carries no App Check debug
   token. It needs the registered debug token in `APP_CHECK_DEBUG_TOKEN` or
   in the gitignored file `.app_check_debug_token`; never commit it.
3. Upload `build/app/outputs/bundle/release/app-release.aab`, through
   internal testing first: only a Play install proves Play Integrity works.

Any Android resource that Dart looks up by name (notification icons etc.)
must be listed in `android/app/src/main/res/raw/keep.xml`;
`test/android_resources_test.dart` enforces it.

## iOS

The App Store app is `za.co.simflightstracker.www`, team L2MPT4ZL6H, automatic
signing. Builds use Swift Package Manager only (no CocoaPods).

Running on a simulator with live data: the iOS App Check SDK ignores a debug
token passed from Dart, so store the registered token (the same
`.app_check_debug_token`, registered for the **iOS** app in Firebase App
Check) in the app's defaults once the app is installed, then launch:

```sh
UDID=<simulator udid>
flutter build ios --simulator --debug && xcrun simctl install $UDID build/ios/iphonesimulator/Runner.app
C=$(xcrun simctl get_app_container $UDID za.co.simflightstracker.www data)
xcrun simctl spawn $UDID defaults write "$C/Library/Preferences/za.co.simflightstracker.www" \
  GACAppCheckDebugToken "$(tr -d '[:space:]' < .app_check_debug_token)"
flutter run -d $UDID
```

It survives reinstalls but not deleting the app. Never commit the token.

Release:
1. Bump `version:` in pubspec.yaml (build number above the one live on the App Store).
2. For ATC push alerts, Firebase needs an APNs auth key (Project settings →
   Cloud Messaging → iOS app). Push and App Attest are declared in
   `ios/Runner/Runner.entitlements`; automatic signing enables them on the
   App ID when archiving.
3. `flutter build ipa`, or open `ios/Runner.xcworkspace` and Product → Archive,
   then upload to App Store Connect.

"Buy me a coffee" is hidden on Apple platforms (`donationsEnabled`);
`test/donations_test.dart` checks it.
