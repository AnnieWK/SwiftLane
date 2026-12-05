/// Google Maps remains opt-in until valid restricted platform keys exist.
///
/// Development builds use OpenStreetMap by default so a missing or invalid
/// Google key never leaves the application with a broken map surface.
const bool useGoogleMaps = bool.fromEnvironment(
  'USE_GOOGLE_MAPS',
  defaultValue: false,
);
