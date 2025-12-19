import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';

class UserDetailsScreen extends ConsumerWidget {
  const UserDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider).value;
    final userData = authState?.userData;
    final role = authState?.role;
    final theme = Theme.of(context);

    if (userData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('User Details')),
        body: const Center(child: Text('No user data available')),
      );
    }

    final isDesigner = role == UserRole.designer;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            final router = GoRouter.of(context);
            // Use pushReplacement to ensure we navigate to chat screen
            router.pushReplacement('/');
          },
          tooltip: 'Back to Chat',
        ),
        title: const Text('User Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authProvider.notifier).logout();
              if (context.mounted) {
                context.go('/');
              }
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundImage: userData.imageUrl != null &&
                            userData.imageUrl!.isNotEmpty
                        ? NetworkImage(userData.imageUrl!)
                        : null,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: userData.imageUrl == null ||
                            userData.imageUrl!.isEmpty
                        ? Text(
                            userData.name.isNotEmpty
                                ? userData.name[0].toUpperCase()
                                : 'U',
                            style: TextStyle(
                              fontSize: 48,
                              color: theme.colorScheme.onPrimaryContainer,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    userData.name,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (userData.email != null && userData.email!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      userData.email!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(
                      isDesigner ? 'Designer' : 'Homeowner',
                      style: const TextStyle(fontSize: 12),
                    ),
                    avatar: Icon(
                      isDesigner ? Icons.palette : Icons.home,
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            // Basic Information
            _buildSectionHeader(theme, 'Basic Information'),
            const SizedBox(height: 12),
            _buildInfoCard(
              theme,
              'ID',
              userData.id,
              Icons.badge,
            ),
            _buildInfoCard(
              theme,
              'Mobile',
              userData.mobile,
              Icons.phone,
            ),
            if (userData.email != null && userData.email!.isNotEmpty)
              _buildInfoCard(
                theme,
                'Email',
                userData.email!,
                Icons.email,
              ),
            if (userData.city != null && userData.city!.isNotEmpty)
              _buildInfoCard(
                theme,
                'City',
                userData.city!,
                Icons.location_city,
              ),
            if (userData.userRoles != null && userData.userRoles!.isNotEmpty)
              _buildInfoCard(
                theme,
                'User Role',
                userData.userRoles!,
                Icons.person_outline,
              ),
            // Designer Specific Information
            if (isDesigner) ...[
              const SizedBox(height: 24),
              _buildSectionHeader(theme, 'Professional Details'),
              const SizedBox(height: 12),
              if (userData.companyName != null &&
                  userData.companyName!.isNotEmpty)
                _buildInfoCard(
                  theme,
                  'Company',
                  userData.companyName!,
                  Icons.business,
                ),
              if (userData.styles != null && userData.styles!.isNotEmpty)
                _buildInfoCard(
                  theme,
                  'Styles',
                  userData.styles!,
                  Icons.style,
                ),
              if (userData.experienceYears != null)
                _buildInfoCard(
                  theme,
                  'Experience',
                  '${userData.experienceYears} years',
                  Icons.work,
                ),
              if (userData.minBudget != null && userData.maxBudget != null)
                _buildInfoCard(
                  theme,
                  'Budget Range',
                  '₹${userData.minBudget!.toStringAsFixed(0)} - ₹${userData.maxBudget!.toStringAsFixed(0)}',
                  Icons.attach_money,
                ),
              if (userData.about != null && userData.about!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 20,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'About',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          userData.about!,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildInfoCard(ThemeData theme, String label, String value, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        subtitle: Text(
          value,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

