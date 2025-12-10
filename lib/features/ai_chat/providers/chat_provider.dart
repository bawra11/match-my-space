import 'package:flutter_riverpod/flutter_riverpod.dart';

class ChatMessage {
  ChatMessage({required this.text, required this.isUser});

  final String text;
  final bool isUser;
}

final chatProvider = NotifierProvider<ChatNotifier, List<ChatMessage>>(
  ChatNotifier.new,
);

class ChatNotifier extends Notifier<List<ChatMessage>> {
  @override
  List<ChatMessage> build() => [
        ChatMessage(
          text:
              'Hi! I am the Match My Space assistant. Tell me your budget, city, and style preferences to find the best designers.',
          isUser: false,
        ),
      ];

  void sendUserMessage(String text) {
    if (text.isEmpty) return;
    state = [
      ...state,
      ChatMessage(text: text, isUser: true),
      ChatMessage(
        text:
            'Noted! I will shortlist designers that match your requirements.',
        isUser: false,
      ),
    ];
  }
}

