import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/token_storage.dart';
import '../data/auth_repository.dart';

enum UserRole { homeowner, designer }

class AuthState {
  const AuthState({this.bundle});

  final TokenBundle? bundle;

  bool get isAuthenticated => bundle != null && bundle!.accessToken.isNotEmpty;
  UserRole? get role {
    final raw = bundle?.role;
    if (raw == 'designer') return UserRole.designer;
    if (raw == 'homeowner') return UserRole.homeowner;
    return null;
  }

  AuthState copyWith({TokenBundle? bundle}) =>
      AuthState(bundle: bundle ?? this.bundle);
}

final authProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<AuthState> {
  late final AuthRepository _repository;

  @override
  FutureOr<AuthState> build() async {
    _repository = ref.read(authRepositoryProvider);
    final saved = await _repository.loadSavedBundle();
    return AuthState(bundle: saved);
  }

  Future<void> loginUser(String username, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final bundle =
          await _repository.loginUser(username: username, password: password);
      return AuthState(bundle: bundle);
    });
  }

  Future<void> loginDesigner(String username, String password) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final bundle = await _repository.loginDesigner(
          username: username, password: password);
      return AuthState(bundle: bundle);
    });
  }

  Future<void> logout() async {
    await _repository.clear();
    state = const AsyncValue.data(AuthState());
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

