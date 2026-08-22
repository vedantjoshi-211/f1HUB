import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for the Dio instance
final dioProvider = Provider<Dio>((ref) {
  return DioClient.getInstance();
});

class DioClient {
  static const String _defaultUrl = 'https://custom-backend-3ml9.onrender.com/v1/';
  static const String baseUrl = String.fromEnvironment('OPENF1_BASE_URL', defaultValue: _defaultUrl);
  static Dio? _instance;

  static Dio getInstance() {
    if (_instance != null) return _instance!;

    _instance = Dio(BaseOptions(
      baseUrl: baseUrl,
      // Render free tier can take up to 30s to cold-start — we give it time.
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Accept': 'application/json',
      },
    ));

    // Retry interceptor: retries up to 3 times with exponential backoff.
    // This silently handles Render cold-starts without showing the user an error.
    _instance!.interceptors.add(_RetryInterceptor(dio: _instance!));

    return _instance!;
  }
}

/// Retries failed requests up to [maxRetries] times with exponential backoff.
/// Handles 500, 502, 503, 504 (server errors) and connection timeouts.
class _RetryInterceptor extends Interceptor {
  final Dio dio;
  static const int _maxRetries = 3;

  _RetryInterceptor({required this.dio});

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final extra = err.requestOptions.extra;
    final retryCount = extra['retry_count'] as int? ?? 0;

    final shouldRetry = retryCount < _maxRetries && _isRetryable(err);

    if (shouldRetry) {
      final waitSeconds = pow(2, retryCount).toInt(); // 1s, 2s, 4s
      debugPrint('⚡ Retry #${retryCount + 1} for ${err.requestOptions.path} in ${waitSeconds}s...');
      await Future.delayed(Duration(seconds: waitSeconds));

      final options = err.requestOptions;
      options.extra['retry_count'] = retryCount + 1;

      try {
        final response = await dio.fetch(options);
        return handler.resolve(response);
      } on DioException catch (e) {
        return handler.next(e);
      }
    }

    return handler.next(err);
  }

  bool _isRetryable(DioException err) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.connectionError) {
      return true;
    }
    final statusCode = err.response?.statusCode;
    return statusCode == 500 ||
        statusCode == 502 ||
        statusCode == 503 ||
        statusCode == 504;
  }
}
