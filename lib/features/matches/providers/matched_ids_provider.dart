import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Provider to store and retrieve matched designer IDs
final matchedDesignerIdsProvider =
    NotifierProvider<MatchedDesignerIdsNotifier, List<String>>(
  MatchedDesignerIdsNotifier.new,
);

class MatchedDesignerIdsNotifier extends Notifier<List<String>> {
  static const String _key = 'matched_designer_ids';

  @override
  List<String> build() {
    // Load IDs asynchronously
    Future.microtask(() => _loadIds());
    return [];
  }

  Future<void> _loadIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ids = prefs.getStringList(_key) ?? [];
      if (ids.isNotEmpty) {
        state = ids;
      }
    } catch (e) {
      // If loading fails, keep empty list
      state = [];
    }
  }

  Future<void> setMatchedIds(List<String> ids) async {
    state = ids;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, ids);
  }

  Future<void> clear() async {
    state = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}

