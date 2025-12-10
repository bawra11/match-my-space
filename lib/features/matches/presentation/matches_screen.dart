import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/ui_helper_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../common_widgets/designer_card.dart';
import '../providers/match_provider.dart';

class MatchesScreen extends ConsumerWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final designers = ref.watch(matchProvider);
    final ui = ref.watch(uiHelperProvider);
    final isAuthed = ref.watch(authProvider).value?.isAuthenticated ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find My Match'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.dashboard_customize_outlined),
            onPressed: () =>
                isAuthed ? context.go('/dashboard') : context.push('/login'),
          )
        ],
      ),
      body: ListView(
        padding: ui.scaledPadding(context, horizontal: 16, vertical: 12),
        children: [
          const Text(
            'Handpicked designers based on your AI brief.',
            style: TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 520,
            child: PageView.builder(
              controller: PageController(viewportFraction: 0.88),
              itemCount: designers.length,
              itemBuilder: (_, index) {
                final designer = designers[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: DesignerCard(
                    designer: designer,
                    onSeeMore: () =>
                        context.push('/portfolio/${designer.id}'),
                    onContact: () => isAuthed
                        ? context.push('/dashboard')
                        : context.push('/login'),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton(
            onPressed: () => context.push('/landing'),
            child: const Text('Back to landing'),
          ),
        ],
      ),
    );
  }
}

