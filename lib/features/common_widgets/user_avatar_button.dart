import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../auth/presentation/login_modal.dart';
import '../auth/providers/auth_provider.dart';

class UserAvatarButton extends ConsumerWidget {
  const UserAvatarButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider).value;
    final isAuthenticated = authState?.isAuthenticated ?? false;

    if (!isAuthenticated) {
      return IconButton(
        icon: const Icon(Icons.login),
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
        tooltip: 'Login',
      );
    }

    // Show user icon when logged in - navigate to user details
    return IconButton(
      icon: const Icon(Icons.person),
      onPressed: () => context.push('/user-details'),
      tooltip: 'User Details',
    );
  }
}
