import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/token_storage.dart';
import '../models/user_data.dart';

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
    try {
      final response = await _api.post<Map<String, dynamic>>(
        ApiEndpoints.loginUser,
        data: {'Username': username, 'Password': password},
        config: ApiRequestConfig(secure: false, showToasts: false),
        options: Options(
          headers: const {
            'Content-Type': 'application/json',
            'Authorization': 'Basic OTk5OTk5OTk5OToxMjM=',
          },
        ),
      );

      // Check if response indicates an error
      if (response.statusCode != null && response.statusCode! >= 400) {
        final errorMessage = _extractErrorMessage(response.data) ??
            'Invalid credentials. Please check your username and password.';
        throw ApiException(message: errorMessage, code: response.statusCode);
      }

      final data = response.data ?? {};
      // API returns user data directly, not a token
      final userId = (data['Id'] ?? '').toString();

      if (userId.isEmpty) {
        throw ApiException(
          message: 'Invalid credentials. Please check your username and password.',
        );
      }

      // Store user data
      final userData = UserData.fromJson(data);
      await _persistUserData(userData);

      return await _persistFromResponse(
        data,
        username: username,
        password: password,
        role: 'homeowner',
        userId: userId,
      );
    } on DioException catch (e) {
      // Extract error message from DioException
      final errorMessage = _extractErrorMessage(e.response?.data) ??
          (e.response?.statusCode == 401 || e.response?.statusCode == 400
              ? 'Invalid credentials. Please check your username and password.'
              : e.message ?? 'Login failed. Please try again.');
      throw ApiException(message: errorMessage, code: e.response?.statusCode);
    }
  }

  Future<TokenBundle> loginDesigner({
    required String username,
    required String password,
  }) async {
    try {
      final response = await _api.post<Map<String, dynamic>>(
        ApiEndpoints.loginDesigner,
        data: {'Username': username, 'Password': password},
        config: ApiRequestConfig(secure: false, showToasts: false),
        options: Options(
          headers: const {
            'Content-Type': 'application/json',
            'Authorization': 'Basic OTk5OTk5OTk5OToxMjM=',
          },
        ),
      );

      // Check if response indicates an error
      if (response.statusCode != null && response.statusCode! >= 400) {
        final errorMessage = _extractErrorMessage(response.data) ??
            'Invalid credentials. Please check your username and password.';
        throw ApiException(message: errorMessage, code: response.statusCode);
      }

      final data = response.data ?? {};
      // Designer login response doesn't include Id, use Mobile as identifier
      // or we might need to fetch it separately
      final userId = (data['Id'] ?? data['Mobile'] ?? username).toString();

      if (userId.isEmpty || data.isEmpty) {
        throw ApiException(
          message: 'Invalid credentials. Please check your username and password.',
        );
      }

      // Store user data
      final userData = UserData.fromJson(data);
      await _persistUserData(userData);

      return await _persistFromResponse(
        data,
        username: username,
        password: password,
        role: 'designer',
        userId: userId,
      );
    } on DioException catch (e) {
      // Extract error message from DioException
      final errorMessage = _extractErrorMessage(e.response?.data) ??
          (e.response?.statusCode == 401 || e.response?.statusCode == 400
              ? 'Invalid credentials. Please check your username and password.'
              : e.message ?? 'Login failed. Please try again.');
      throw ApiException(message: errorMessage, code: e.response?.statusCode);
    }
  }

  Future<TokenBundle> registerUser(Map<String, dynamic> payload) async {
    final response = await _api.post<Map<String, dynamic>>(
      ApiEndpoints.registerUser,
      data: payload,
      config: const ApiRequestConfig(secure: false),
      options: Options(
        headers: {'Content-Type': 'application/json'},
      ),
    );

    final data = response.data ?? {};
    // Registration returns {Message: "success"}
    // After successful registration, auto-login the user
    final username = payload['Mobile']?.toString() ?? '';
    final password = payload['Password']?.toString() ?? '';

    if (data['Message'] == 'success' && username.isNotEmpty && password.isNotEmpty) {
      // Auto-login after registration
      return await loginUser(username: username, password: password);
    }

    // If auto-login fails, create a minimal bundle
    return await _persistFromResponse(
      data,
      username: username,
      password: password,
      role: 'homeowner',
      userId: '',
    );
  }

  Future<TokenBundle> registerDesigner(Map<String, dynamic> payload) async {
    final response = await _api.post<Map<String, dynamic>>(
      ApiEndpoints.registerDesigner,
      data: payload,
      config: const ApiRequestConfig(secure: false),
      options: Options(
        headers: {'Content-Type': 'application/json'},
      ),
    );

    final data = response.data ?? {};
    // Registration returns {Message: "success"}
    // After successful registration, auto-login the designer
    final username = payload['Mobile']?.toString() ?? '';
    final password = payload['Password']?.toString() ?? '';

    if (data['Message'] == 'success' && username.isNotEmpty && password.isNotEmpty) {
      // Auto-login after registration
      return await loginDesigner(username: username, password: password);
    }

    // If auto-login fails, create a minimal bundle
    return await _persistFromResponse(
      data,
      username: username,
      password: password,
      role: 'designer',
      userId: '',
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
      options: Options(contentType: Headers.formUrlEncodedContentType),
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

  Future<void> clear() async {
    await _storage.clear();
    await _clearUserData();
  }

  /// Fetch user data after login
  Future<UserData?> getUserData(String userId, String role) async {
    try {
      final endpoint = role == 'designer'
          ? '${ApiEndpoints.getDesignerData}$userId'
          : '${ApiEndpoints.getUserData}$userId';

      final response = await _api.get<Map<String, dynamic>>(
        endpoint,
        config: const ApiRequestConfig(showToasts: false),
      );

      final data = response.data ?? {};
      final userData = UserData.fromJson(data);

      // Persist user data
      await _persistUserData(userData);

      return userData;
    } catch (_) {
      // Try to load from cache if API fails
      return await _loadUserData();
    }
  }

  static const String _userDataKey = 'mms_user_data';

  Future<void> _persistUserData(UserData userData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userDataKey, jsonEncode(userData.toJson()));
  }

  Future<UserData?> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userDataKey);
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserData.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  /// Load user data from cache only (for app startup)
  Future<UserData?> loadCachedUserData() async {
    return await _loadUserData();
  }

  Future<void> _clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userDataKey);
  }

  Future<TokenBundle> _persistFromResponse(
    Map<String, dynamic> data, {
    required String username,
    required String password,
    required String role,
    String? userId,
  }) async {
    // Since API doesn't return access tokens, we use a session identifier
    // The userId is extracted from the response or passed explicitly
    final extractedUserId = userId ??
        (data['Id'] ?? data['id'] ?? data['user_id'] ?? data['Mobile'] ?? username).toString();

    final bundle = TokenBundle(
      // Use userId as a session identifier since there's no actual token
      accessToken: extractedUserId.isNotEmpty ? 'session_$extractedUserId' : 'session_$username',
      expiresIn: 86400 * 30, // 30 days session
      timestamp: DateTime.now(),
      role: role,
      userId: extractedUserId,
      username: username,
      password: password,
    );

    await _storage.persist(bundle);
    return bundle;
  }

  /// Extract error message from API response
  String? _extractErrorMessage(dynamic responseData) {
    if (responseData == null) return null;

    if (responseData is Map<String, dynamic>) {
      // Try common error message fields
      return responseData['message'] as String? ??
          responseData['Message'] as String? ??
          responseData['error'] as String? ??
          responseData['Error'] as String? ??
          responseData['errorMessage'] as String? ??
          responseData['ErrorMessage'] as String?;
    }

    if (responseData is String) {
      return responseData;
    }

    return null;
  }
}
