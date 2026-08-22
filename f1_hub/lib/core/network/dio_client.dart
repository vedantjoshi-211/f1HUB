import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for the Dio instance
final dioProvider = Provider<Dio>((ref) {
  return DioClient.getInstance();
});

class DioClient {
  static const String _defaultUrl = 'https://custom-backend-3ml9.onrender.com/';
  static const String baseUrl = String.fromEnvironment('OPENF1_BASE_URL', defaultValue: _defaultUrl);
  static Dio? _instance;

  static Dio getInstance() {
    if (_instance != null) return _instance!;

    _instance = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
      },
    ));

    // Add interceptors for logging or error handling
    _instance!.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Log request if needed
          return handler.next(options);
        },
        onResponse: (response, handler) {
          // Log response if needed
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          // Handle global errors here
          return handler.next(e);
        },
      ),
    );

    return _instance!;
  }
}
