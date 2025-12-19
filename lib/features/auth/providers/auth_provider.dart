import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/token_storage.dart';
import '../data/auth_repository.dart';
import '../models/user_data.dart';

enum UserRole { homeowner, designer }

class AuthState {
  const AuthState({this.bundle, this.userData});

  final TokenBundle? bundle;
  final UserData? userData;

  bool get isAuthenticated => bundle != null && bundle!.accessToken.isNotEmpty;
  UserRole? get role {
    final raw = bundle?.role;
    if (raw == 'designer') return UserRole.designer;
    if (raw == 'homeowner') return UserRole.homeowner;
    return null;
  }

  AuthState copyWith({TokenBundle? bundle, UserData? userData}) =>
      AuthState(
        bundle: bundle ?? this.bundle,
        userData: userData ?? this.userData,
      );
}

final authProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<AuthState> {
  late final AuthRepository _repository;

  @override
  FutureOr<AuthState> build() async {
    _repository = ref.read(authRepositoryProvider);
    final saved = await _repository.loadSavedBundle();
    if (saved != null && saved.userId.isNotEmpty && !saved.isExpired) {
      // Try to load user data from cache first (faster)
      UserData? userData = await _repository.loadCachedUserData();

      // If cache miss, try API
      if (userData == null) {
        try {
          userData = await _repository.getUserData(saved.userId, saved.role);
        } catch (_) {
          // API failed - continue without user data
        }
      }

      return AuthState(bundle: saved, userData: userData);
    }
    // Token expired or doesn't exist - clear everything
    if (saved != null && saved.isExpired) {
      await _repository.clear();
    }
    return const AuthState();
  }

  Future<void> loginUser(String username, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      // Wait for successful login response
      final bundle =
          await _repository.loginUser(username: username, password: password);

      // User data is already stored during login, load from cache
      UserData? userData = await _repository.loadCachedUserData();

      // If cache miss, try API
      if (userData == null) {
        try {
          userData = await _repository.getUserData(bundle.userId, bundle.role);
        } catch (_) {
          // User data fetch failed, but login was successful
        }
      }

      return AuthState(bundle: bundle, userData: userData);
    });
  }

  Future<void> loginDesigner(String username, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      // Wait for successful login response
      final bundle = await _repository.loginDesigner(
          username: username, password: password);

      // User data is already stored during login, load from cache
      UserData? userData = await _repository.loadCachedUserData();

      // If cache miss, try API
      if (userData == null) {
        try {
          userData = await _repository.getUserData(bundle.userId, bundle.role);
        } catch (_) {
          // User data fetch failed, but login was successful
        }
      }

      return AuthState(bundle: bundle, userData: userData);
    });
  }

  Future<void> registerUser(Map<String, dynamic> payload) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      // Register and auto-login
      final bundle = await _repository.registerUser(payload);

      // User data is already stored during auto-login, load from cache
      UserData? userData = await _repository.loadCachedUserData();

      // If cache miss, try API
      if (userData == null) {
        try {
          userData = await _repository.getUserData(bundle.userId, bundle.role);
        } catch (_) {
          // User data fetch failed, but registration was successful
        }
      }

      return AuthState(bundle: bundle, userData: userData);
    });
  }

  Future<void> registerDesigner(Map<String, dynamic> payload) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      // Register and auto-login
      final bundle = await _repository.registerDesigner(payload);

      // User data is already stored during auto-login, load from cache
      UserData? userData = await _repository.loadCachedUserData();

      // If cache miss, try API
      if (userData == null) {
        try {
          userData = await _repository.getUserData(bundle.userId, bundle.role);
        } catch (_) {
          // User data fetch failed, but registration was successful
        }
      }

      return AuthState(bundle: bundle, userData: userData);
    });
  }

  Future<void> logout() async {
    await _repository.clear();
    state = const AsyncValue.data(AuthState());
  }

  /// Refresh user data (useful after profile updates)
  Future<void> refreshUserData() async {
    final current = state.value;
    if (current?.bundle == null || current!.bundle!.userId.isEmpty) return;

    try {
      final userData = await _repository.getUserData(
        current.bundle!.userId,
        current.bundle!.role,
      );
      state = AsyncValue.data(
        current.copyWith(userData: userData),
      );
    } catch (_) {
      // Silently fail - user data refresh is not critical
    }
  }

  Future<bool> refreshToken() async {
    final current = state.value?.bundle ?? await _repository.loadSavedBundle();
    if (current == null) return false;
    try {
      final refreshed = await _repository.refresh(current);
      state = AsyncValue.data(AuthState(bundle: refreshed));
      return true;
    } catch (_) {
      await logout();
      return false;
    }
  }
}

