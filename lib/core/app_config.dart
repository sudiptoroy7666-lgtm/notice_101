import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const Duration mockGetDelay = Duration(seconds: 5);
  static const Duration mockPostDelay = Duration(milliseconds: 500);
  static const Duration dioReceiveTimeout = Duration(seconds: 15);
  static const Duration dioConnectTimeout = Duration(seconds: 10);

  // Kept enabled so an assessor can trigger deterministic demo states.
  static const bool enableMockTools = true;

  static bool get showDebugTools => enableMockTools || kDebugMode;
}
