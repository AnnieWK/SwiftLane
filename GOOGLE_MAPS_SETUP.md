# Google Maps setup

SwiftLane uses the official `google_maps_flutter` plugin. Google Maps requires
a Google Cloud project with billing enabled. Create separate restricted keys
for each platform and enable the corresponding APIs.

## Android

Enable **Maps SDK for Android**, then replace
`YOUR_ANDROID_GOOGLE_MAPS_API_KEY` in:

`android/app/src/main/AndroidManifest.xml`

Restrict the key to the Android application ID `com.swiftlane.swiftlane` and
the signing certificate fingerprint.

## iOS

Enable **Maps SDK for iOS**, then replace `YOUR_IOS_GOOGLE_MAPS_API_KEY` in:

`ios/Runner/AppDelegate.swift`

Restrict the key to the app's iOS bundle identifier.

## Web

Enable **Maps JavaScript API**, then replace `YOUR_WEB_GOOGLE_MAPS_API_KEY` in:

`web/index.html`

Restrict the key to the exact web origins used to host SwiftLane. Add the
Geocoding API if landmark lookup will be served through Google on the web.

Pass that same restricted web key to Flutter so landmark lookup can call the
Geocoding API:

```powershell
flutter run -d chrome --dart-define=USE_GOOGLE_MAPS=true `
  --dart-define=GOOGLE_MAPS_API_KEY=YOUR_WEB_KEY
```

For a release build:

```powershell
flutter build web --dart-define=USE_GOOGLE_MAPS=true `
  --dart-define=GOOGLE_MAPS_API_KEY=YOUR_WEB_KEY
```

Never reuse an unrestricted key across platforms or commit production keys to
source control.

Driver Directions requests are sent through the authenticated Supabase Edge
Function in `supabase/functions/google-route`. Configure its server-only key as
described in `SUPABASE_SETUP.md`; do not expose that key with `--dart-define`.

Without `USE_GOOGLE_MAPS=true`, SwiftLane automatically uses its OpenStreetMap
development fallback. This prevents an invalid or missing Google key from
displaying a broken map.
