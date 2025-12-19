import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/ui_helper_service.dart';
import '../../auth/presentation/login_modal.dart';
import '../../auth/providers/auth_provider.dart';
import '../../common_widgets/designer_card.dart';
import '../../common_widgets/smart_button.dart';
import '../providers/match_provider.dart';

class MatchesScreen extends ConsumerWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(matchProvider);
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
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.read(matchProvider.notifier).refresh(),
            tooltip: 'Refresh matches',
          ),
          IconButton(
            icon: const Icon(Icons.dashboard_customize_outlined),
            onPressed: () {
              if (isAuthed) {
                context.go('/dashboard');
              } else {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  barrierColor: Colors.black54,
                  isDismissible: true,
                  enableDrag: true,
                  builder: (sheetContext) => const LoginModal(),
                );
              }
            },
          )
        ],
      ),
      body: matchesAsync.when(
        data: (designers) {
          if (designers.isEmpty) {
            return Center(
              child: Padding(
                padding: ui.scaledPadding(context, horizontal: 16, vertical: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 64,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No matches found',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Complete the AI chat to get designer matches.',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    SmartButtonIcon(
                      variant: SmartButtonVariant.filled,
                      onPressed: () => context.go('/'),
                      icon: const Icon(Icons.chat),
                      label: const Text('Start AI Chat'),
                    ),
                  ],
                ),
              ),
            );
          }

          return PageView.builder(
            controller: PageController(viewportFraction: 0.88),
            itemCount: designers.length,
            itemBuilder: (_, index) {
              final designer = designers[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: DesignerCard(
                  designer: designer,
                  onSeeMore: () =>
                      context.push('/portfolio/${designer.id}'),
                  onContact: () {
                    if (isAuthed) {
                      context.push('/dashboard');
                    } else {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        barrierColor: Colors.black54,
                        isDismissible: true,
                        enableDrag: true,
                        builder: (sheetContext) => const LoginModal(),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Loading matches...',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        error: (error, stack) => Center(
          child: Padding(
            padding: ui.scaledPadding(context, horizontal: 16, vertical: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  'Failed to load matches',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SmartButtonIcon(
                  variant: SmartButtonVariant.filled,
                  onPressed: () async {
                    await ref.read(matchProvider.notifier).refresh();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  loadingText: 'Refreshing...',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

