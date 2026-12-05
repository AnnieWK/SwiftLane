import 'package:flutter/foundation.dart';

const _configuredApiUrl = String.fromEnvironment('SWIFTLANE_API_URL');

String get swiftLaneApiUrl {
  if (_configuredApiUrl.isNotEmpty) return _configuredApiUrl;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3000';
  }
  return 'http://localhost:3000';
}
