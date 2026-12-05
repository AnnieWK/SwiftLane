# SwiftLane

Accra to Kumasi dispatch and delivery app. Bicycle, scooter, motorcycle,
car, van, and truck couriers handle parcel deliveries, built from the Trippo
Flutter ride sharing tutorial series (Egon Castle, YouTube) and
reskinned as SwiftLane.

Tutorial series this is based on:
https://www.youtube.com/watch?v=aBXKBvCSAMI&list=PL2OW6kiTqhAw2e9YlaxHzK0j8UWoswgJF

## What is different from Trippo

* Branding: navy #0D2139 and orange #EE9A22, pulled straight from the
  SwiftLane logo, replace Trippo's palette everywhere (theme, buttons,
  map markers, timeline).
* Trippo books a person to ride in a car. SwiftLane books a courier to
  carry a parcel, so the vehicle picker includes bicycle, scooter,
  motorcycle, car, van, and truck options.
* Map centers between Accra and Kumasi with twelve branded pickup
  points across both cities (see lib/core/constants/pickup_points.dart).
* Booking from a pickup point is the standard fare. Booking from
  anywhere else automatically adds a GHS 15 off point fee, calculated
  in lib/models/ride_request.dart.
* Driver app, admin panel, and Stripe payment screens from the full
  Trippo series are left out. This build covers the rider side only,
  matching the midterm brief.

## Map provider

This build uses the official `google_maps_flutter` plugin on Android,
iOS, and web. It displays fixed SwiftLane locations, custom pins, route
tracking, and landmark-to-nearest-point search. Google Maps requires a
billed Google Cloud project and restricted platform API keys. Follow
`GOOGLE_MAPS_SETUP.md` before running a map-enabled build.

Development builds use an OpenStreetMap fallback by default, so the map remains
usable when Google API keys have not been configured.

## What still needs your own setup before it runs on a device

1. Google Maps API keys for Android, iOS, or web. Follow
   `GOOGLE_MAPS_SETUP.md` and replace the platform placeholders.
2. Firebase project (only needed once you turn on real login)
   Run flutterfire configure inside this folder after installing the
   FlutterFire CLI. That generates firebase_options.dart. Then follow
   the TODO comments in lib/main.dart, lib/screens/auth/login_screen.dart,
   and lib/screens/auth/signup_screen.dart to wire up firebase_auth.
   Until you do this, login and signup are mocked so you can demo the
   whole flow without a backend.

## Project structure

```
lib/
  core/
    constants/app_colors.dart      brand colors
    constants/pickup_points.dart   the 12 pickup points and surcharge amount
    theme/app_theme.dart           MaterialApp theme
  models/
    pickup_point.dart
    ride_request.dart              fare and surcharge calculation
    user_model.dart
  screens/
    splash/            logo splash
    onboarding/         3 slide intro
    auth/               login and signup (mocked, Firebase TODOs inline)
    home/               map with pickup point markers
    ride/               select pickup and destination, confirm fare, track
    profile/
  widgets/
```

## Running it

```
flutter pub get
flutter run
```

Google Maps and landmark lookup require an internet connection. Maps do
not render until the appropriate platform key is configured.

## Suggested next steps for the midterm

* Add the driver side flow (tutorial parts cover this after the rider
  flow is done) if the brief asks for both sides of the marketplace.
* Wire ride_history_screen.dart to a live Firestore stream once
  Firebase is configured, the TODO comment shows the shape expected.
