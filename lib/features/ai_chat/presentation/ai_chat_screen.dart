import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/ui_helper_service.dart';
import '../../ai_chat/providers/chat_provider.dart';
import '../../common_widgets/section_header.dart';
import '../../common_widgets/smart_button.dart';
import '../../common_widgets/user_avatar_button.dart';
import '../../matches/providers/match_provider.dart';

class AiChatScreen extends ConsumerStatefulWidget {
  const AiChatScreen({super.key});

  @override
  ConsumerState<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends ConsumerState<AiChatScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _hasTextInput = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() {
        _hasTextInput = _controller.text.trim().isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ui = ref.watch(uiHelperProvider);
    final messages = ref.watch(chatProvider);
    final matchesAsync = ref.watch(matchProvider);
    final hasMatches = matchesAsync.maybeWhen(
      data: (designers) => designers.isNotEmpty,
      orElse: () => false,
    );
    final chatLoading = ref.watch(chatLoadingProvider);
    final hasChatHistory = messages.length > 1; // More than just initial message

    return Scaffold(
      appBar: AppBar(
        title: const Text('Match My Space Assistant'),
        actions: const [UserAvatarButton()],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/landing'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: ui.scaledPadding(context, horizontal: 16, vertical: 12),
            child: SectionHeader(
              title: 'Tell us about your project',
              subtitle:
                  'The AI concierge captures requirements and finds designer matches.',
              trailing: hasChatHistory
                  ? SmartButton(
                      variant: SmartButtonVariant.text,
                      onPressed: () {
                        ref.read(chatProvider.notifier).clearHistory();
                      },
                      child: const Text('Clear Chat'),
                    )
                  : null,
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: messages.length + (ref.watch(chatLoadingProvider) ? 1 : 0),
              itemBuilder: (context, index) {
                // Show loading indicator at the end if loading
                if (index == messages.length && ref.watch(chatLoadingProvider)) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Thinking...',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final msg = messages[index];
                final alignment =
                    msg.isUser ? Alignment.centerRight : Alignment.centerLeft;
                final color = msg.isUser
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Theme.of(context).colorScheme.surfaceContainerHighest;
                return Align(
                  alignment: alignment,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(msg.text),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: ui.scaledPadding(context, horizontal: 16, vertical: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        decoration: const InputDecoration(
                          hintText: 'Describe your style, budget, city...',
                        ),
                        onSubmitted: (value) async {
                          final trimmedValue = value.trim();
                          if (trimmedValue.isNotEmpty) {
                            await ref
                                .read(chatProvider.notifier)
                                .sendUserMessage(trimmedValue);
                            _controller.clear();
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    SmartButtonIcon(
                      variant: SmartButtonVariant.filled,
                      enabled: _hasTextInput && !chatLoading,
                      loading: chatLoading,
                      onPressed: () async {
                        final trimmedValue = _controller.text.trim();
                        if (trimmedValue.isNotEmpty) {
                          await ref
                              .read(chatProvider.notifier)
                              .sendUserMessage(trimmedValue);
                          _controller.clear();
                        }
                      },
                      icon: const Icon(Icons.send),
                      label: const Text('Send'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // SizedBox(
                //   width: double.infinity,
                //   child: SmartButton(
                //     variant: SmartButtonVariant.filled,
                //     enabled: !_isFetchingMatches,
                //     loading: _isFetchingMatches,
                //     loadingText: 'Processing...',
                //     onPressed: () async {
                //       setState(() {
                //         _isFetchingMatches = true;
                //       });

                //       try {
                //         // DEV SHORTCUT: use hardcoded payload for AI matches
                //         const hardcodedMessage =
                //             'please find me matches';
                //           final hardcodedHistory = [
                //           {
                //             'role': 'assistant',
                //             'text':
                //                 "Hi there! 👋\nI'm your Matchmaking AI — tell me a little about you and I'll find the best designers for you.\nWant to start with a quick question?",
                //           },
                //           {
                //             'role': 'user',
                //             'text':
                //                 "1bhk office, modern design style, immediate in  Kurla Bombay with 1 lakh budget and no special requirements",
                //           },
                //           {
                //             'role': 'assistant',
                //             'text': "Thank you for sharing your details!\nJust to confirm: you're looking for a modern design for a 1BHK office in Kurla Bombay, with a budget of ₹1 lakh and no special requirements, correct?\nIf everything is accurate, I'll find the perfect designers for you! Let me know if there's anything else you’d like to add."
                //           },
                //         ];

                //         // Update chat screen to reflect the payload
                //         ref.read(chatProvider.notifier).setMessagesFromHistory(hardcodedHistory);

                //         // Add the final user message to chat (without calling API)
                //         ref.read(chatProvider.notifier).addUserMessage(hardcodedMessage);

                //         // Fetch matches from AI with hardcoded payload
                //         await ref.read(matchProvider.notifier).fetchMatchesFromAI(
                //               message: hardcodedMessage,
                //               history: hardcodedHistory,
                //             );

                //         // Navigate to matches screen
                //         if (mounted && context.mounted) {
                //           context.go('/matches');
                //         }
                //       } finally {
                //         if (mounted) {
                //           setState(() {
                //             _isFetchingMatches = false;
                //           });
                //         }
                //       }
                //     },
                //     child: const Text('Find My Match (Dev)'),
                //   ),
                // ),
                // const SizedBox(height: 12),
                if (hasMatches)
                  SizedBox(
                    width: double.infinity,
                    child: SmartButton(
                      variant: SmartButtonVariant.tonal,
                      onPressed: () => context.go('/matches'),
                      child: const Text('See Matches'),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

