import 'package:dio/dio.dart';

/// What to tell the user when a call fails. The server's own `error` text is
/// written for people, so it wins; [fallback] covers everything else.
String messageFor(
  Object error, {
  String fallback = 'Something went wrong. Please try again.',
}) {
  if (error is! DioException) return fallback;
  final data = error.response?.data;
  if (data is Map && data['error'] is String) return data['error'] as String;
  if (isOfflineError(error)) {
    return 'Could not reach Kiraya Central. Check your connection and try again.';
  }
  return fallback;
}

/// The request never got an answer: no network, or the server took too long.
bool isOfflineError(Object error) =>
    error is DioException && error.response == null;
