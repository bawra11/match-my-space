import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/ai_chat/presentation/ai_chat_screen.dart';
import '../features/auth/presentation/login_modal.dart';
import '../features/auth/presentation/user_details_screen.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/landing/presentation/landing_screen.dart';
import '../features/matches/presentation/matches_screen.dart';
import '../features/portfolio/presentation/portfolio_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  final auth = authState.asData?.value;
  final isAuthed = auth?.isAuthenticated ?? false;

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final needsAuth = _requiresAuth(state.matchedLocation);

      // Wait for auth to resolve before making routing decisions
      if (authState.isLoading) return null;

      // Allow all users (authenticated or not) to access chat screen (/)
      if (state.matchedLocation == '/') {
        return null;
      }

      if (!isAuthed && needsAuth) {
        // Show login bottom sheet on current route instead of navigating
        final from = Uri.encodeComponent(state.matchedLocation);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (rootNavigatorKey.currentContext != null) {
            showModalBottomSheet(
              context: rootNavigatorKey.currentContext!,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              barrierColor: Colors.black54,
              isDismissible: true,
              enableDrag: true,
              builder: (sheetContext) => LoginModal(redirectLocation: from),
            );
          }
        });
        // Don't navigate, stay on current route
        return null;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const AiChatScreen()),
      GoRoute(path: '/landing', builder: (_, __) => const LandingScreen()),
      GoRoute(path: '/matches', builder: (_, __) => const MatchesScreen()),
      GoRoute(
        path: '/portfolio/:id',
        builder: (context, state) =>
            PortfolioScreen(id: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(path: '/dashboard', builder: (_, __) => const DashboardScreen()),
      GoRoute(
        path: '/user-details',
        builder: (_, __) => const UserDetailsScreen(),
      ),
    ],
    errorBuilder: (_, __) => const LandingScreen(),
  );
});

bool _requiresAuth(String location) {
  return location.startsWith('/dashboard') ||
      location.startsWith('/matches') ||
      location.startsWith('/portfolio');
}

