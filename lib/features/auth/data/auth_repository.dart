import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/token_storage.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    ref.read(apiServiceProvider),
    ref.read(tokenStorageProvider),
  );
});

class AuthRepository {
  AuthRepository(this._api, this._storage);

  final ApiService _api;
  final TokenStorage _storage;

  Future<TokenBundle> loginUser({
    required String username,
    required String password,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      ApiEndpoints.loginUser,
      data: {'Username': username, 'Password': password},
      config: const ApiRequestConfig(secure: false),
      options: Options(
        headers: const {
          'Content-Type': 'application/json',
          'Authorization': 'Basic OTk5OTk5OTk5OToxMjM=',
        },
      ),
    );
    return _persistFromResponse(
      response.data ?? {},
      username: username,
      password: password,
      role: 'homeowner',
    );
  }

  Future<TokenBundle> loginDesigner({
    required String username,
    required String password,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      ApiEndpoints.loginDesigner,
      data: {'Username': username, 'Password': password},
      config: const ApiRequestConfig(secure: false),
      options: Options(
        headers: const {
          'Content-Type': 'application/json',
          'Authorization': 'Basic OTk5OTk5OTk5OToxMjM=',
        },
      ),
    );
    return _persistFromResponse(
      response.data ?? {},
      username: username,
      password: password,
      role: 'designer',
    );
  }

  Future<TokenBundle> registerUser(Map<String, dynamic> payload) async {
    final response = await _api.post<Map<String, dynamic>>(
      ApiEndpoints.registerUser,
      data: payload,
      config: const ApiRequestConfig(secure: false),
    );
    return _persistFromResponse(
      response.data ?? {},
      username: payload['Mobile']?.toString() ?? '',
      password: payload['Password']?.toString() ?? '',
      role: 'homeowner',
    );
  }

  Future<TokenBundle> registerDesigner(Map<String, dynamic> payload) async {
    final response = await _api.post<Map<String, dynamic>>(
      ApiEndpoints.registerDesigner,
      data: payload,
      config: const ApiRequestConfig(secure: false),
    );
    return _persistFromResponse(
      response.data ?? {},
      username: payload['Mobile']?.toString() ?? '',
      password: payload['Password']?.toString() ?? '',
      role: 'designer',
    );
  }

  Future<TokenBundle> refresh(TokenBundle bundle) async {
    final response = await _api.post<Map<String, dynamic>>(
      ApiEndpoints.refreshToken,
      data: {
        'username': bundle.username ?? '',
        'password': bundle.password ?? '',
        'grant_type': 'password',
      },
      config: const ApiRequestConfig(
        secure: false,
        showToasts: false,
        throwOnError: true,
      ),
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
      ),
    );

    final data = response.data ?? {};

    final refreshed = TokenBundle(
      accessToken: (data['access_token'] ?? data['token'] ?? '') as String,
      expiresIn: (data['expires_in'] ?? 1800) as int,
      timestamp: DateTime.now(),
      role: bundle.role,
      userId: bundle.userId,
      username: bundle.username,
      password: bundle.password,
    );
    await _storage.persist(refreshed);
    return refreshed;
  }

  Future<TokenBundle?> loadSavedBundle() => _storage.read();

  Future<void> clear() => _storage.clear();

  TokenBundle _persistFromResponse(
    Map<String, dynamic> data, {
    required String username,
    required String password,
    required String role,
  }) {
    final bundle = TokenBundle(
      accessToken: (data['access_token'] ??
              data['token'] ??
              data['accessToken'] ??
              '') as String,
      expiresIn: (data['expires_in'] ?? data['expiresIn'] ?? 1800) as int,
      timestamp: DateTime.now(),
      role: role,
      userId: (data['user_id'] ?? data['id'] ?? '0').toString(),
      username: username,
      password: password,
    );

    _storage.persist(bundle);
    return bundle;
  }
}

