import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/services/api_service.dart';
import '../../matches/providers/match_provider.dart';

class ChatMessage {
  ChatMessage({required this.text, required this.isUser});

  final String text;
  final bool isUser;
}

final chatProvider = NotifierProvider<ChatNotifier, List<ChatMessage>>(
  ChatNotifier.new,
);

final chatLoadingProvider = NotifierProvider<ChatLoadingNotifier, bool>(
  ChatLoadingNotifier.new,
);

class ChatLoadingNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setLoading(bool value) {
    state = value;
  }
}

class ChatNotifier extends Notifier<List<ChatMessage>> {
  @override
  List<ChatMessage> build() => [
        ChatMessage(
          text:
              "Hi there! 👋\nI'm your Matchmaking AI — tell me a little about you and I'll find the best designers for you.\nWant to start with a quick question?",
          isUser: false,
        ),
      ];

  /// Send a user message and get AI response
  Future<void> sendUserMessage(String text) async {
    if (text.isEmpty) return;

    // Add user message to state
    state = [
      ...state,
      ChatMessage(text: text, isUser: true),
    ];

    // Set loading state
    ref.read(chatLoadingProvider.notifier).setLoading(true);

    try {
      // Get API service
      final apiService = ref.read(apiServiceProvider);

      // Convert current chat to history format
      final history = toHistoryFormat();

      // Call AI API
      final response = await apiService.post<Map<String, dynamic>>(
        ApiEndpoints.askAI,
        data: {
          'message': text,
          'history': history,
        },
        config: const ApiRequestConfig(secure: false),
        options: Options(
          headers: const {
            'Content-Type': 'application/json',
          },
        ),
      );

      final data = response.data ?? {};
      final aiResponse = data['ai'] as String? ?? '';

      // Parse HTML response to extract text (remove HTML tags)
      final cleanText = _parseHtmlResponse(aiResponse);

      // Add AI response to state
      state = [
        ...state,
        ChatMessage(text: cleanText, isUser: false),
      ];
    } catch (e) {
      // On error, add a fallback message
      state = [
        ...state,
        ChatMessage(
          text: 'I apologize, but I encountered an error. Please try again.',
          isUser: false,
        ),
      ];
    } finally {
      // Clear loading state
      ref.read(chatLoadingProvider.notifier).setLoading(false);
    }
  }

  /// Parse HTML response to extract readable text
  String _parseHtmlResponse(String html) {
    if (html.isEmpty) return '';

    // Remove HTML tags and decode entities
    String text = html
        .replaceAll(RegExp(r'<[^>]*>'), '') // Remove HTML tags
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .trim();

    // Clean up multiple spaces
    text = text.replaceAll(RegExp(r'\s+'), ' ');

    return text.isEmpty ? 'Thank you for your message!' : text;
  }

  /// Clear chat history and start a new session
  void clearHistory() {
    state = [
      ChatMessage(
        text:
            "Hi there! 👋\nI'm your Matchmaking AI — tell me a little about you and I'll find the best designers for you.\nWant to start with a quick question?",
        isUser: false,
      ),
    ];
    // Also clear matches when chat is cleared
    ref.read(matchProvider.notifier).clearMatches();
  }

  /// Set chat messages from history format (for dev shortcut)
  void setMessagesFromHistory(List<Map<String, String>> history) {
    state = history.map((item) {
      final role = item['role'] ?? 'assistant';
      final text = item['text'] ?? '';
      // Parse HTML to clean text
      final cleanText = _parseHtmlResponse(text);
      return ChatMessage(
        text: cleanText,
        isUser: role == 'user',
      );
    }).toList();
  }

  /// Add a user message without calling API (for dev shortcut)
  void addUserMessage(String text) {
    if (text.isEmpty) return;
    state = [
      ...state,
      ChatMessage(text: text, isUser: true),
    ];
  }

  /// Convert chat messages to API history format
  List<Map<String, String>> toHistoryFormat() {
    return state.map((msg) => {
      'role': msg.isUser ? 'user' : 'assistant',
      'text': msg.text,
    }).toList();
  }

  /// Get the last user message or build a comprehensive message
  String getLastUserMessage() {
    final userMessages = state.where((msg) => msg.isUser).toList();
    if (userMessages.isEmpty) {
      return 'Find me matches';
    }

    // If there's only one user message, use it
    if (userMessages.length == 1) {
      return userMessages.first.text;
    }

    // Combine all user messages into a comprehensive message
    final allUserTexts = userMessages.map((msg) => msg.text).join(', ');
    return allUserTexts;
  }
}

