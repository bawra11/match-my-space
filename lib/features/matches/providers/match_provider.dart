import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/matches_repository.dart';
import '../models/designer.dart';
import 'matched_ids_provider.dart';

/// Provider for the list of matched designers
/// Fetches from API based on matched designer IDs (stored from AI chat)
final matchProvider =
    AsyncNotifierProvider<MatchNotifier, List<Designer>>(MatchNotifier.new);

class MatchNotifier extends AsyncNotifier<List<Designer>> {
  @override
  Future<List<Designer>> build() async {
    // Return empty list initially - matches will be set via fetchMatchesFromAI
    return [];
  }

  /// Refresh the matches list
  Future<void> refresh() async {
    // Just reload current state - matches come directly from API response
    state = state.when(
      data: (matches) => AsyncValue.data(matches),
      loading: () => const AsyncValue.loading(),
      error: (_, __) => const AsyncValue.data([]),
    );
  }

  /// Set matched designer IDs (typically from AI chat results)
  Future<void> setMatchedIds(List<String> ids) async {
    await ref.read(matchedDesignerIdsProvider.notifier).setMatchedIds(ids);
    // Trigger rebuild by invalidating
    ref.invalidateSelf();
  }

  /// Fetch matches from AI chat API
  Future<void> fetchMatchesFromAI({
    required String message,
    required List<Map<String, String>> history,
  }) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final repository = ref.read(matchesRepositoryProvider);
      final response = await repository.askAIForMatches(
        message: message,
        history: history,
      );

      // Parse matches from response - use directly, no need to call getDesignerData
      final matchesData = response['matches'] as List<dynamic>? ?? [];
      final newDesigners = matchesData
          .map((match) => Designer.fromJson(match as Map<String, dynamic>))
          .toList();

      // Get existing designers from current state
      final existingDesigners = state.maybeWhen(
        data: (designers) => designers,
        orElse: () => <Designer>[],
      );

      // Create a map to track unique designers by ID
      final Map<String, Designer> uniqueDesigners = {};

      // Add existing designers first
      for (final designer in existingDesigners) {
        if (designer.id.isNotEmpty) {
          uniqueDesigners[designer.id] = designer;
        }
      }

      // Add new designers (will overwrite if duplicate ID, keeping the new one)
      for (final designer in newDesigners) {
        if (designer.id.isNotEmpty) {
          uniqueDesigners[designer.id] = designer;
        }
      }

      // Convert back to list
      final allDesigners = uniqueDesigners.values.toList();

      // Store matched IDs for future reference (but don't fetch from API)
      final ids = allDesigners.map((d) => d.id).where((id) => id.isNotEmpty).toList();
      if (ids.isNotEmpty) {
        await ref.read(matchedDesignerIdsProvider.notifier).setMatchedIds(ids);
      }

      // Return combined unique list of designers
      return allDesigners;
    });
  }

  /// Clear all matches
  void clearMatches() {
    state = const AsyncValue.data([]);
    ref.read(matchedDesignerIdsProvider.notifier).clear();
  }
}

/// Provider for a single designer by ID
final designerByIdProvider =
    FutureProvider.family<Designer?, String>((ref, id) async {
  if (id.isEmpty) return null;
  try {
    final repository = ref.read(matchesRepositoryProvider);
    return await repository.getDesignerById(id);
  } catch (e) {
    return null;
  }
});

