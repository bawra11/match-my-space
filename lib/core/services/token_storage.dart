import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage();
});

class TokenBundle {
  const TokenBundle({
    required this.accessToken,
    required this.expiresIn,
    required this.timestamp,
    required this.role,
    required this.userId,
    this.username,
    this.password,
  });

  final String accessToken;
  final int expiresIn;
  final DateTime timestamp;
  final String role;
  final String userId;
  final String? username;
  final String? password;

  bool get isExpired =>
      DateTime.now().isAfter(timestamp.add(Duration(seconds: expiresIn - 30)));

  Map<String, dynamic> toJson() => {
        'access_token': accessToken,
        'expires_in': expiresIn,
        'timestamp': timestamp.toIso8601String(),
        'role': role,
        'user_id': userId,
        'username': username,
        'password': password,
      };

  factory TokenBundle.fromJson(Map<String, dynamic> json) {
    return TokenBundle(
      accessToken: json['access_token'] as String,
      expiresIn: json['expires_in'] as int? ?? 0,
      timestamp: DateTime.parse(json['timestamp'] as String),
      role: json['role'] as String? ?? 'homeowner',
      userId: json['user_id'] as String? ?? '',
      username: json['username'] as String?,
      password: json['password'] as String?,
    );
  }
}

class TokenStorage {
  static const _key = 'mms_token_bundle';

  Future<void> persist(TokenBundle bundle) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(bundle.toJson()));
  }

  Future<TokenBundle?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return TokenBundle.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

