import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heycyan_companion/core/routing/app_router.dart';
import 'package:heycyan_companion/core/theme/app_theme.dart';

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
    return MaterialApp.router(
      title: 'HeyCyan companion',
      debugShowCheckedModeBanner: false,
      
      // Declarative GoRouter configuration
      routerConfig: appRouter,
      
      // Clean Minimalist Red Light Theme
      theme: AppTheme.lightTheme,
      themeMode: ThemeMode.light,
    );
  }
}
