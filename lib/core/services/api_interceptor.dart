import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_provider.dart';
import 'api_service.dart';
import 'toaster_service.dart';
import 'token_storage.dart';

class ApiInterceptor extends Interceptor {
  ApiInterceptor(this._ref);

  final Ref _ref;

  TokenStorage get _tokenStorage => _ref.read(tokenStorageProvider);
  ToasterService get _toaster => _ref.read(toasterServiceProvider);

  @override
  Future<void> onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final config = ApiRequestConfig.fromExtra(options.extra);
    if (config.secure) {
      var bundle =
          _ref.read(authProvider).value?.bundle ?? await _tokenStorage.read();

      if (bundle != null && bundle.isExpired) {
        final refreshed = await _attemptRefresh();
        if (refreshed) {
          bundle = _ref.read(authProvider).value?.bundle ??
              await _tokenStorage.read();
        } else {
          await _ref.read(authProvider.notifier).logout();
        }
      }

      if (bundle?.accessToken.isNotEmpty == true) {
        options.headers['Authorization'] = 'Bearer ${bundle!.accessToken}';
      }
    }
    super.onRequest(options, handler);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final config = ApiRequestConfig.fromExtra(err.requestOptions.extra);
    final status = err.response?.statusCode;
    final isGet = err.requestOptions.method.toUpperCase() == 'GET';

    if (status == 401 && config.retryOnAuthFailure) {
      final refreshed = await _attemptRefresh();
      if (refreshed) {
        final retryResponse = await _retry(err.requestOptions);
        return handler.resolve(retryResponse);
      }
    }

    if (status == 401) {
      await _ref.read(authProvider.notifier).logout();
    }

    if (isGet && config.enableRetry) {
      final retried = await _retryWithBackoff(err.requestOptions);
      if (retried != null) return handler.resolve(retried);
    }

    _handleError(err, config.showToasts);

    if (config.throwOnError) {
      return handler.reject(
        err.copyWith(
          error: ApiException(
            message: err.message ?? 'Unknown error',
            code: status,
          ),
        ),
      );
    }

    super.onError(err, handler);
  }

  void _handleError(DioException err, bool showToast) {
    if (!showToast) return;
    final status = err.response?.statusCode;

    final isTimeout = err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.sendTimeout;
    if (isTimeout) {
      _toaster.showError('Slow network, please retry.');
      return;
    }

    if (err.type == DioExceptionType.connectionError ||
        err.type == DioExceptionType.unknown) {
      _toaster.showError('Offline. Check your connection.');
      return;
    }

    switch (status) {
      case 400:
        _toaster.showError('Bad request');
        break;
      case 401:
        _toaster.showError('Session expired. Please login again.');
        break;
      case 403:
        _toaster.showError('Access denied');
        break;
      case 404:
        _toaster.showError('Not found');
        break;
      case 500:
        _toaster.showError('Server error');
        break;
      default:
        _toaster.showError('Something went wrong');
    }
  }

  Future<bool> _attemptRefresh() async {
    try {
      return await _ref.read(authProvider.notifier).refreshToken();
    } catch (_) {
      return false;
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions options) async {
    final dio = _ref.read(dioProvider);
    return dio.fetch<dynamic>(options);
  }

  Future<Response<dynamic>?> _retryWithBackoff(RequestOptions request) async {
    Response<dynamic>? lastResponse;
    for (var attempt = 0; attempt < 2; attempt++) {
      await Future.delayed(Duration(milliseconds: 400 * (1 << attempt)));
      try {
        lastResponse = await _retry(request);
        if (lastResponse.statusCode != null &&
            lastResponse.statusCode! < 400) {
          return lastResponse;
        }
      } catch (_) {
        // ignore and continue retrying
      }
    }
    return lastResponse;
  }
}

