import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/navigation/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/init/app_initializer.dart';
import 'core/init/supabase_initializer.dart';
import 'core/error/app_error_boundary.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final container = ProviderContainer();
  await AppInitializer.initialize(container);
  await SupabaseInitializer.initialize();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const AppErrorBoundary(
        child: ShopManagerMobileApp(),
      ),
    ),
  );
}

class ShopManagerMobileApp extends StatelessWidget {
  const ShopManagerMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Shop Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}
