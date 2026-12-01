import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'providers/user_provider.dart';
import 'services/analytics_service.dart';
import 'main.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return switch (storage.themeMode) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});

class CyberFitApp extends ConsumerWidget {
  const CyberFitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final themeMode = ref.watch(themeModeProvider);

    // Apply the user's RGPD analytics consent whenever it changes.
    ref.listen(userStreamProvider, (previous, next) {
      final consent = next.valueOrNull?.analyticsConsent ?? false;
      AnalyticsService.setConsent(consent);
    });

    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      locale: const Locale('fr', 'FR'),
    );
  }
}
