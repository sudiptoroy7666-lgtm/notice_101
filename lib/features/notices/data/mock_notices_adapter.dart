import 'dart:convert';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';

import '../../../core/app_config.dart';
import '../../../core/mock_controls.dart';

class MockNoticesAdapter implements HttpClientAdapter {
  MockNoticesAdapter({
    required List<Map<String, dynamic>> seedNotices,
    required MockControls controls,
    required Connectivity connectivity,
    this.getDelay = AppConfig.mockGetDelay,
    this.postDelay = AppConfig.mockPostDelay,
  })  : _notices = seedNotices
            .map((notice) => Map<String, dynamic>.from(notice))
            .toList(),
        _controls = controls,
        _connectivity = connectivity;

  final List<Map<String, dynamic>> _notices;
  final MockControls _controls;
  final Connectivity _connectivity;
  final Duration getDelay;
  final Duration postDelay;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? _requestStream,
    Future<void>? _cancelFuture,
  ) async {
    final connection = await _connectivity.checkConnectivity();
    if (connection.contains(ConnectivityResult.none)) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'Device is offline.',
      );
    }

    final method = options.method.toUpperCase();
    final path = options.uri.path;
    final isReadRequest = method == 'GET';
    await Future<void>.delayed(isReadRequest ? getDelay : postDelay);

    if (isReadRequest && _consumeLoadFailure()) {
      return _jsonResponse(503, <String, dynamic>{'message': 'Load failed.'});
    }
    if (!isReadRequest && _consumeSaveFailure()) {
      return _jsonResponse(503, <String, dynamic>{'message': 'Save failed.'});
    }

    if (method == 'GET' && path == '/notices') {
      final now = DateTime.now();
      var notices = _controls.forceEmptyResponse
          ? <Map<String, dynamic>>[]
          : _notices;
      if (options.uri.queryParameters['filter'] == 'unread') {
        notices = notices.where((item) => item['is_read'] == false).toList();
      }

      final responseNotices = notices.map((item) {
        final copy = Map<String, dynamic>.from(item);
        final ageMinutes = (copy.remove('age_minutes') as num?)?.toInt() ?? 0;
        copy['published_at'] = now
            .subtract(Duration(minutes: ageMinutes))
            .toIso8601String();
        return copy;
      }).toList();

      return _jsonResponse(200, <String, dynamic>{
        'server_time': now.toIso8601String(),
        'notices': responseNotices,
      });
    }

    if (method == 'POST' && path == '/notices/read-all') {
      var updated = 0;
      for (final notice in _notices) {
        if (notice['is_read'] != true) updated++;
        notice['is_read'] = true;
      }
      return _jsonResponse(200, <String, dynamic>{'updated': updated});
    }

    final segments = path.split('/').where((segment) => segment.isNotEmpty).toList();
    if (method == 'POST' && segments.length == 3 && segments[0] == 'notices') {
      final id = segments[1];
      final action = segments[2];
      final index = _notices.indexWhere((notice) => notice['id'] == id);
      if (index < 0 || (action != 'read' && action != 'unread')) {
        return _jsonResponse(404, <String, dynamic>{'message': 'Notice not found.'});
      }
      final isRead = action == 'read';
      _notices[index]['is_read'] = isRead;
      return _jsonResponse(200, <String, dynamic>{
        'id': id,
        'is_read': isRead,
      });
    }

    return _jsonResponse(404, <String, dynamic>{'message': 'Endpoint not found.'});
  }

  bool _consumeLoadFailure() {
    if (!_controls.failNextLoad) return false;
    _controls.failNextLoad = false;
    return true;
  }

  bool _consumeSaveFailure() {
    if (!_controls.failNextSave) return false;
    _controls.failNextSave = false;
    return true;
  }

  ResponseBody _jsonResponse(int statusCode, Object body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
