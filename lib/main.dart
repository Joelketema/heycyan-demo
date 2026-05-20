import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heycyan_companion/core/routing/app_router.dart';
import 'package:heycyan_companion/core/theme/app_theme.dart';
import 'package:heycyan_companion/core/theme/theme_provider.dart';

void main() {
  // Ensure widget bindings are initialized before configuring background threads
  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(
    const ProviderScope(
      child: HeyCyanCompanionApp(),
    ),
  );
}

class HeyCyanCompanionApp extends ConsumerWidget {
  const HeyCyanCompanionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Reactively watch theme toggles
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'HeyCyan companion',
      debugShowCheckedModeBanner: false,
      
      // Declarative GoRouter configuration
      routerConfig: appRouter,
      
      // Premium High-Fidelity Custom Themes
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
    );
  }
}
