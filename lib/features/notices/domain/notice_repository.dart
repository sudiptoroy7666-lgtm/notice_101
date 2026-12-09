import 'notice.dart';

abstract interface class NoticeRepository {
  Future<List<Notice>> fetchNotices();

  /// Returns false only when the API save succeeded but local persistence did not.
  /// API failures are thrown as [NoticeFailure].
  Future<bool> markRead(String id);
  Future<bool> markUnread(String id);
  Future<bool> markAllRead(List<String> ids);
}

sealed class NoticeFailure implements Exception {
  const NoticeFailure();
}

final class NetworkFailure extends NoticeFailure {
  const NetworkFailure();
}

final class ServerFailure extends NoticeFailure {
  const ServerFailure();
}
