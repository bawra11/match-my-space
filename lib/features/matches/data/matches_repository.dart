import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/services/api_service.dart';
import '../models/designer.dart';

final matchesRepositoryProvider = Provider<MatchesRepository>((ref) {
  return MatchesRepository(ref.read(apiServiceProvider));
});

class MatchesRepository {
  MatchesRepository(this._api);

  final ApiService _api;

  /// Fetch a single designer by ID
  Future<Designer> getDesignerById(String id) async {
    final response = await _api.get<Map<String, dynamic>>(
      '${ApiEndpoints.getDesignerData}$id',
      config: const ApiRequestConfig(showToasts: true),
    );

    final data = response.data ?? {};
    return Designer.fromJson(data);
  }

  /// Fetch multiple designers by their IDs
  Future<List<Designer>> getDesignersByIds(List<String> ids) async {
    final designers = <Designer>[];
    for (final id in ids) {
      try {
        final designer = await getDesignerById(id);
        designers.add(designer);
      } catch (e) {
        // Skip failed fetches, continue with others
        continue;
      }
    }
    return designers;
  }

  /// Fetch all available designers (if API supports listing)
  /// This is a placeholder - adjust based on actual API endpoint
  Future<List<Designer>> getAllDesigners() async {
    // If there's a list endpoint, use it here
    // For now, this would need designer IDs from somewhere (e.g., chat context)
    // You might want to store matched designer IDs from the AI chat
    return [];
  }

  /// Ask AI for matches based on chat history
  Future<Map<String, dynamic>> askAIForMatches({
    required String message,
    required List<Map<String, String>> history,
  }) async {
    final response = await _api.post<Map<String, dynamic>>(
      ApiEndpoints.askAI,
      data: {
        'message': message,
        'history': history,
      },
      config: const ApiRequestConfig(secure: false),
      options: Options(
        headers: const {
          'Content-Type': 'application/json',
        },
      ),
    );

    return response.data ?? {};
  }
}

