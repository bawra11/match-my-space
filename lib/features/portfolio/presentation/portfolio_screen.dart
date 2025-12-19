import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../auth/presentation/login_modal.dart';
import '../../auth/providers/auth_provider.dart';
import '../../common_widgets/section_header.dart';
import '../../common_widgets/smart_button.dart';
import '../../matches/models/designer.dart';
import '../../matches/providers/match_provider.dart';

class PortfolioScreen extends ConsumerWidget {
  const PortfolioScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final designerAsync = ref.watch(designerByIdProvider(id));
    final role = ref.watch(authProvider).value?.role;
    final theme = Theme.of(context);

    return designerAsync.when(
      data: (designer) {
        if (designer == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Designer')),
            body: const Center(child: Text('Designer not found')),
          );
        }
        return _buildDesignerContent(context, designer, role, theme);
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Designer')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        appBar: AppBar(title: const Text('Designer')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: theme.colorScheme.error),
              const SizedBox(height: 16),
              Text('Failed to load designer', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(error.toString(), style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesignerContent(
    BuildContext context,
    Designer designer,
    UserRole? role,
    ThemeData theme,
  ) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/matches');
            }
          },
          tooltip: 'Back',
        ),
        title: Text(designer.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_outline),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                barrierColor: Colors.black54,
                isDismissible: true,
                enableDrag: true,
                builder: (sheetContext) => const LoginModal(),
              );
            },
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
              Chip(
                label: Text(designer.city),
                backgroundColor: theme.colorScheme.secondaryContainer,
                labelStyle: TextStyle(color: theme.colorScheme.onSecondaryContainer),
              ),
              const SizedBox(width: 8),
              ...designer.tags.map((t) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Chip(
                      label: Text(t),
                      backgroundColor: theme.colorScheme.secondaryContainer,
                      labelStyle: TextStyle(color: theme.colorScheme.onSecondaryContainer),
                    ),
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
                child: SmartButton(
                  variant: SmartButtonVariant.outlined,
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      barrierColor: Colors.black54,
                      isDismissible: true,
                      enableDrag: true,
                      builder: (sheetContext) => const LoginModal(),
                    );
                  },
                  child: const Text('Save Profile'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SmartButton(
                  variant: SmartButtonVariant.filled,
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      barrierColor: Colors.black54,
                      isDismissible: true,
                      enableDrag: true,
                      builder: (sheetContext) => const LoginModal(),
                    );
                  },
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

