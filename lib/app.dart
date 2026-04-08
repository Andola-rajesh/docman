import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers/app_providers.dart';
import 'screens/home/app_shell.dart';
import 'screens/security/pin_setup_screen.dart';
import 'screens/security/splash_screen.dart';
import 'screens/security/unlock_screen.dart';
import 'theme/app_theme.dart';

class DocManApp extends ConsumerStatefulWidget {
  const DocManApp({super.key});

  @override
  ConsumerState<DocManApp> createState() => _DocManAppState();
}

class _DocManAppState extends ConsumerState<DocManApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      ref.read(lockControllerProvider.notifier).lock();
    }
  }

  @override
  Widget build(BuildContext context) {
    final startup = ref.watch(startupProvider);
    final security = ref.watch(lockControllerProvider);

    return MaterialApp(
      title: 'DocMan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.buildTheme(),
      home: startup.when(
        data: (_) {
          if (!security.pinConfigured) {
            return const PinSetupScreen();
          }
          if (security.locked) {
            return const UnlockScreen();
          }
          return const AppShell();
        },
        loading: () => const SplashScreen(),
        error: (error, stackTrace) => SplashScreen(
          subtitle: error.toString(),
        ),
      ),
    );
  }
}

