import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../../common_widgets/section_header.dart';
import '../../matches/providers/match_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider).value;
    final role = authState?.role ?? UserRole.homeowner;
    final designers = ref.watch(matchProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(role == UserRole.homeowner
            ? 'Homeowner Dashboard'
            : 'Designer Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionHeader(
            title: role == UserRole.homeowner ? 'Chats' : 'Leads',
            subtitle: role == UserRole.homeowner
                ? 'Stay connected with designers'
                : 'New homeowner inquiries',
            trailing: TextButton(
              onPressed: () {},
              child: const Text('View all'),
            ),
          ),
          const SizedBox(height: 12),
          ...designers.map(
            (d) => ListTile(
              leading: CircleAvatar(backgroundImage: NetworkImage(d.imageUrl)),
              title: Text(role == UserRole.homeowner ? d.name : 'Lead from ${d.city}'),
              subtitle: Text(role == UserRole.homeowner
                  ? d.tags.join(', ')
                  : 'Budget: ₹1L - ₹3L'),
              trailing: Icon(
                role == UserRole.homeowner
                    ? Icons.chat_bubble_outline
                    : Icons.trending_up,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SectionHeader(
            title: role == UserRole.homeowner ? 'Saved profiles' : 'Project summaries',
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: const Icon(Icons.bookmark_added_outlined),
              title: Text(role == UserRole.homeowner
                  ? 'Saved designers show up here'
                  : 'Your project stats and conversion will appear here'),
              subtitle: const Text('Powered by Riverpod state'),
            ),
          ),
        ],
      ),
    );
  }
}

