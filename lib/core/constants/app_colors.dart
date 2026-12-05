import 'package:flutter/material.dart';

/// Colors sampled directly from the SwiftLane logo.
/// Navy is the brand base, orange is the accent used on the routing
/// line in the mark, so it is reserved for actions, active states,
/// and highlights only.
class AppColors {
  AppColors._();

  static const Color navy = Color(0xFF0D2139);
  static const Color navyLight = Color(0xFF1A3A5C);
  static const Color navyDark = Color(0xFF081526);

  static const Color orange = Color(0xFFEE9A22);
  static const Color orangeLight = Color(0xFFF7B85B);
  static const Color orangeDark = Color(0xFFCC7F10);

  static const Color white = Color(0xFFFFFFFF);
  static const Color offWhite = Color(0xFFF6F7F9);
  static const Color grey = Color(0xFF8C97A5);
  static const Color greyLight = Color(0xFFE3E7EC);

  static const Color success = Color(0xFF2E9E5B);
  static const Color error = Color(0xFFD64545);

  // Used on the map for the pickup point markers, kept close to the
  // orange accent so branded pickup points read as "on brand".
  static const Color pickupMarker = orange;
  // Used for the off point / custom pickup marker to visually flag
  // that a surcharge applies.
  static const Color offPointMarker = error;
}
