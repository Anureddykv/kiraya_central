import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:kiraya_central/app/config/app_config.dart';

class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? _createDio() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (e, handler) {
          // Address and status only: bodies and headers carry passwords and tokens.
          debugPrint(
            '[API] ${e.requestOptions.method} ${e.requestOptions.uri.path} -> '
            '${e.response?.statusCode ?? e.type.name}',
          );
          if (e.response?.statusCode == 401 &&
              e.requestOptions.headers.containsKey('Authorization')) {
            onUnauthorized?.call();
          }
          handler.next(e);
        },
      ),
    );
  }

  final Dio _dio;
  static ApiClient? _instance;

  static ApiClient get instance {
    _instance ??= ApiClient();
    return _instance!;
  }

  @visibleForTesting
  static set instance(ApiClient client) => _instance = client;

  static Dio _createDio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.instance.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        // Dio picks the content type from the body: JSON for a map, multipart for a form.
        headers: {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException e, ErrorInterceptorHandler handler) {
          if (e.type == DioExceptionType.connectionError ||
              e.type == DioExceptionType.connectionTimeout ||
              e.type == DioExceptionType.receiveTimeout ||
              e.error is SocketException) {
            final netError = DioException(
              requestOptions: e.requestOptions,
              error: 'No internet connection. Please check your network and try again.',
              type: DioExceptionType.connectionError,
            );
            return handler.next(netError);
          }
          return handler.next(e);
        },
      ),
    );

    return dio;
  }

  /// Called when the server refuses our token: it expired, or the password was changed.
  void Function()? onUnauthorized;

  void setBearerToken(String? token) {
    if (token != null && token.isNotEmpty) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  /// For the few things that fetch by themselves, such as `Image.network`.
  Map<String, String> get authHeaders => {
        'Authorization': ?_dio.options.headers['Authorization'] as String?,
      };

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    ProgressCallback? onSendProgress,
  }) async {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      onSendProgress: onSendProgress,
    );
  }

  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Options? options,
    ProgressCallback? onSendProgress,
  }) async {
    return _dio.put<T>(
      path,
      data: data,
      options: options,
      onSendProgress: onSendProgress,
    );
  }

  /// Saves the answer to a file, named by [savePath] once its type is known.
  Future<void> download(String path, String Function(String? mime) savePath) =>
      _dio.download(
        path,
        (Headers h) => savePath(h.value(Headers.contentTypeHeader)),
        options: Options(headers: authHeaders),
      );

  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Options? options,
  }) async {
    return _dio.delete<T>(
      path,
      data: data,
      options: options,
    );
  }
}
