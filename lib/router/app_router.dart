import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/ai_chat/presentation/ai_chat_screen.dart';
import '../features/auth/presentation/login_modal.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/landing/presentation/landing_screen.dart';
import '../features/matches/presentation/matches_screen.dart';
import '../features/portfolio/presentation/portfolio_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  final isAuthed = authState.value?.isAuthenticated ?? false;

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final loggingIn = state.matchedLocation == '/login';
      if (!isAuthed && _requiresAuth(state.matchedLocation)) {
        return '/login';
      }
      if (isAuthed && loggingIn) return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const AiChatScreen(),
      ),
      GoRoute(
        path: '/landing',
        builder: (_, __) => const LandingScreen(),
      ),
      GoRoute(
        path: '/matches',
        builder: (_, __) => const MatchesScreen(),
      ),
      GoRoute(
        path: '/portfolio/:id',
        builder: (context, state) =>
            PortfolioScreen(id: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: '/dashboard',
        builder: (_, __) => const DashboardScreen(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/login',
        pageBuilder: (context, state) {
          return CustomTransitionPage(
            opaque: false,
            barrierColor: Colors.black54,
            transitionDuration: const Duration(milliseconds: 250),
            child: const Material(
              color: Colors.transparent,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: FractionallySizedBox(
                  heightFactor: 0.65,
                  child: LoginModal(),
                ),
              ),
            ),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              final slide = Tween<Offset>(
                begin: const Offset(0, 0.2),
                end: Offset.zero,
              ).animate(animation);
              return SlideTransition(position: slide, child: child);
            },
          );
        },
      ),
    ],
    errorBuilder: (_, __) => const LandingScreen(),
  );
});

bool _requiresAuth(String location) {
  return location.startsWith('/dashboard');
}

