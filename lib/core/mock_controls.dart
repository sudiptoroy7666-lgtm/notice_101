import 'package:flutter_riverpod/flutter_riverpod.dart';

class MockControls {
  bool failNextLoad = false;
  bool failNextSave = false;
  bool forceEmptyResponse = false;
}

final mockControlsProvider = Provider<MockControls>((ref) {
  throw UnimplementedError('MockControls must be provided in main.dart.');
});
