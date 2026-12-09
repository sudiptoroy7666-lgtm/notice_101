import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class ReadStateStorage {
  ReadStateStorage(this._preferences);

  static const String storageKey = 'notice_read_overrides_v1';
  final SharedPreferences _preferences;
  Future<void> _writeQueue = Future<void>.value();

  Map<String, bool> readOverrides() {
    final raw = _preferences.getString(storageKey);
    if (raw == null || raw.isEmpty) return <String, bool>{};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return <String, bool>{};
      return decoded.map<String, bool>((key, value) {
        if (value is! bool) throw const FormatException('Invalid read flag.');
        return MapEntry(key.toString(), value);
      });
    } on FormatException {
      return <String, bool>{};
    }
  }

  Future<bool> saveOverrides(Map<String, bool> updates) {
    final result = Completer<bool>();
    _writeQueue = _writeQueue.then((_) async {
      try {
        // Serialize concurrent writes so two notice saves cannot overwrite
        // each other's local read-state changes.
        final merged = readOverrides()..addAll(updates);
        result.complete(
          await _preferences.setString(storageKey, jsonEncode(merged)),
        );
      } on Object catch (error, stackTrace) {
        result.completeError(error, stackTrace);
      }
    });
    return result.future;
  }
}
