import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/services/toaster_service.dart';
import 'core/theme/app_theme.dart';
import 'router/app_router.dart';

class MatchMySpaceApp extends ConsumerWidget {
  const MatchMySpaceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final theme = ref.watch(appThemeProvider);
    final themeMode = ref.watch(themeModeProvider);
    final toaster = ref.watch(toasterServiceProvider);

    return MaterialApp.router(
      title: 'Match My Space',
      theme: theme.light,
      darkTheme: theme.dark,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: toaster.messengerKey,
    );
  }
}

