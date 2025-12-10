import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/api_endpoints.dart';
import 'api_interceptor.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
    ),
  );

  dio.interceptors.add(ApiInterceptor(ref));

  if (!kReleaseMode) {
    dio.interceptors.add(
      LogInterceptor(
        request: true,
        requestBody: true,
        responseBody: true,
        responseHeader: false,
      ),
    );
  }

  return dio;
});

final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService(ref.read(dioProvider));
});

class ApiRequestConfig {
  const ApiRequestConfig({
    this.secure = true,
    this.showToasts = true,
    this.throwOnError = false,
    this.retryOnAuthFailure = true,
    this.enableRetry = true,
  });

  final bool secure;
  final bool showToasts;
  final bool throwOnError;
  final bool retryOnAuthFailure;
  final bool enableRetry;

  Map<String, dynamic> toExtra() => {
        'secure': secure,
        'showToasts': showToasts,
        'throwOnError': throwOnError,
        'retryOnAuthFailure': retryOnAuthFailure,
        'enableRetry': enableRetry,
      };

  factory ApiRequestConfig.fromExtra(Map<String, dynamic> extra) {
    return ApiRequestConfig(
      secure: extra['secure'] as bool? ?? true,
      showToasts: extra['showToasts'] as bool? ?? true,
      throwOnError: extra['throwOnError'] as bool? ?? false,
      retryOnAuthFailure: extra['retryOnAuthFailure'] as bool? ?? true,
      enableRetry: extra['enableRetry'] as bool? ?? true,
    );
  }

  factory ApiRequestConfig.fromOptions(Options? options) =>
      ApiRequestConfig.fromExtra(options?.extra ?? {});

  Options attachTo(Options? options) {
    final current = options ?? Options();
    current.extra = {...current.extra ?? {}, ...toExtra()};
    return current;
  }
}

class ApiException implements Exception {
  ApiException({required this.message, this.code});

  final String message;
  final int? code;

  @override
  String toString() => 'ApiException($code): $message';
}

class ApiService {
  ApiService(this._dio);

  final Dio _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? query,
    ApiRequestConfig config = const ApiRequestConfig(),
    Options? options,
  }) {
    return _dio.get<T>(
      path,
      queryParameters: query,
      options: config.attachTo(options),
    );
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    ApiRequestConfig config = const ApiRequestConfig(),
    Options? options,
  }) {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: query,
      options: config.attachTo(options),
    );
  }
}

