import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/services/ui_helper_service.dart';
import '../../common_widgets/section_header.dart';

class LandingScreen extends ConsumerWidget {
  const LandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = ref.watch(uiHelperProvider);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: ui.scaledPadding(context, horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroSection(ui: ui),
              const SizedBox(height: 24),
              _HowItWorks(ui: ui),
              const SizedBox(height: 24),
              _ValuePromise(ui: ui),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: () => context.push('/login'),
                      child: const Text('Login / Register'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => context.go('/'),
                      child: const Text('Try AI Chat'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/'),
        label: const Text('AI Chat'),
        icon: const Icon(Icons.smart_toy_outlined),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.ui});

  final UiHelperService ui;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: ui.scaledPadding(context, horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primaryContainer,
                theme.colorScheme.secondaryContainer,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Design your perfect space.\nPowered by AI + top designers.',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Upload your requirements, get matched, chat, and book designers in minutes.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: const [
                  Chip(label: Text('AI Concierge')),
                  Chip(label: Text('Verified Designers')),
                  Chip(label: Text('Cross-platform')),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks({required this.ui});
  final UiHelperService ui;

  @override
  Widget build(BuildContext context) {
    final steps = [
      'Chat with the AI to capture budget, style, and timeline.',
      'Review curated designer matches.',
      'Browse portfolios, then chat or call.',
      'Book and track your project in the dashboard.',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'How it works',
          subtitle: 'Animated walkthrough',
        ),
        const SizedBox(height: 12),
        ...steps.map(
          (s) => ListTile(
            leading: const Icon(Icons.check_circle_outline),
            title: Text(s),
          ),
        ),
      ],
    );
  }
}

class _ValuePromise extends StatelessWidget {
  const _ValuePromise({required this.ui});
  final UiHelperService ui;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(
          title: 'Why Match My Space?',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _ValueCard(
              title: 'Fast matchmaking',
              description: 'AI shortlists designers based on your exact needs.',
              icon: Icons.flash_on,
              theme: theme,
            ),
            _ValueCard(
              title: 'Quality assurance',
              description: 'Curated designers with transparent pricing.',
              icon: Icons.verified,
              theme: theme,
            ),
            _ValueCard(
              title: 'Stay on track',
              description: 'Dashboard for chats, statuses, and saved profiles.',
              icon: Icons.dashboard_customize,
              theme: theme,
            ),
          ],
        ),
      ],
    );
  }
}

class _ValueCard extends StatelessWidget {
  const _ValueCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.theme,
  });

  final String title;
  final String description;
  final IconData icon;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 240,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(height: 8),
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(description),
            ],
          ),
        ),
      ),
    );
  }
}

