import 'package:dio/dio.dart';

import '../domain/notice.dart';
import '../domain/notice_repository.dart';
import 'read_state_storage.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  NoticeRepositoryImpl({required Dio dio, required ReadStateStorage storage})
      : _dio = dio,
        _storage = storage;

  final Dio _dio;
  final ReadStateStorage _storage;

  @override
  Future<List<Notice>> fetchNotices() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/notices');
      final payload = response.data;
      if (payload == null || payload['notices'] is! List) {
        throw const ServerFailure();
      }

      final overrides = _storage.readOverrides();
      final parsed = <Notice>[];
      for (final item in payload['notices'] as List<dynamic>) {
        if (item is! Map) continue;
        try {
          final notice = Notice.fromJson(Map<String, dynamic>.from(item));
          parsed.add(notice.copyWith(
            isRead: overrides[notice.id] ?? notice.isRead,
          ));
        } on Object {
          // Ignore a malformed individual fixture; a malformed envelope fails above.
        }
      }
      return parsed;
    } on DioException catch (error) {
      throw _mapDioFailure(error);
    } on NoticeFailure {
      rethrow;
    } on Object {
      throw const ServerFailure();
    }
  }

  @override
  Future<bool> markRead(String id) async {
    await _post('/notices/$id/read');
    return _persist(<String, bool>{id: true});
  }

  @override
  Future<bool> markUnread(String id) async {
    await _post('/notices/$id/unread');
    return _persist(<String, bool>{id: false});
  }

  @override
  Future<bool> markAllRead(List<String> ids) async {
    if (ids.isEmpty) return true;
    await _post('/notices/read-all');
    return _persist(<String, bool>{for (final id in ids) id: true});
  }

  Future<void> _post(String path) async {
    try {
      await _dio.post<Object?>(path);
    } on DioException catch (error) {
      throw _mapDioFailure(error);
    } on NoticeFailure {
      rethrow;
    } on Object {
      throw const ServerFailure();
    }
  }

  Future<bool> _persist(Map<String, bool> updates) async {
    try {
      return await _storage.saveOverrides(updates);
    } on Object {
      // The API already acknowledged the write. Do not turn this into an API failure.
      return false;
    }
  }

  NoticeFailure _mapDioFailure(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => const NetworkFailure(),
      _ => const ServerFailure(),
    };
  }
}
