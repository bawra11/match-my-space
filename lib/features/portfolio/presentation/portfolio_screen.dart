import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/providers/auth_provider.dart';
import '../../common_widgets/section_header.dart';
import '../../matches/providers/match_provider.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final designer = ref.watch(designerByIdProvider(id));
    final role = ref.watch(authProvider).value?.role;
    final theme = Theme.of(context);

    if (designer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Designer')),
        body: const Center(child: Text('Designer not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(designer.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            onPressed: () => context.push('/login'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.network(designer.imageUrl, height: 220, fit: BoxFit.cover),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Chip(label: Text(designer.city)),
              const SizedBox(width: 8),
              ...designer.tags.map((t) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Chip(label: Text(t)),
                  )),
            ],
          ),
          const SizedBox(height: 12),
          Text(designer.bio, style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          const SectionHeader(
            title: 'Gallery',
            subtitle: 'Recent work highlights',
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (_, index) => ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  designer.imageUrl,
                  width: 180,
                  fit: BoxFit.cover,
                ),
              ),
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemCount: 3,
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(
            title: 'Pricing & Expertise',
            subtitle: 'Indicative ranges and focus areas',
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('₹50K - ₹2.5L', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('Modular, Turnkey, Styling'),
                  const SizedBox(height: 8),
                  Text('Variant: ${role == UserRole.designer ? "Designer view (Leads, stats soon)" : "Homeowner view (Contact & Save)"}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push('/login'),
                  child: const Text('Save Profile'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () => context.push('/login'),
                  child: const Text('Contact Now'),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}

