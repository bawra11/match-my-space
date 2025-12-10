import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/ui_helper_service.dart';
import '../../ai_chat/providers/chat_provider.dart';
import '../../common_widgets/section_header.dart';

class AiChatScreen extends ConsumerWidget {
  const AiChatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(uiHelperProvider);
    final messages = ref.watch(chatProvider);
    final controller = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Match My Space Assistant'),
        actions: [
          IconButton(
            icon: const Icon(Icons.login),
            onPressed: () => context.push('/login'),
          ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/landing'),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: ui.scaledPadding(context, horizontal: 16, vertical: 12),
            child: const SectionHeader(
              title: 'Tell us about your project',
              subtitle:
                  'The AI concierge captures requirements and finds designer matches.',
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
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
                        controller: controller,
                        decoration: const InputDecoration(
                          hintText: 'Describe your style, budget, city...',
                        ),
                        onSubmitted: (value) {
                          ref
                              .read(chatProvider.notifier)
                              .sendUserMessage(value.trim());
                          controller.clear();
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton.icon(
                      onPressed: () {
                        ref
                            .read(chatProvider.notifier)
                            .sendUserMessage(controller.text.trim());
                        controller.clear();
                      },
                      icon: const Icon(Icons.send),
                      label: const Text('Send'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.go('/landing'),
                        child: const Text('Back to Landing'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => context.go('/matches'),
                        child: const Text('Find My Match'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

