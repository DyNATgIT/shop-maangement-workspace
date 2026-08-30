import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/app_initializer.dart';
import 'app/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Resolve shared preferences first and inject into the provider graph.
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  final ProviderContainer container = ProviderContainer(
    overrides: <Override>[sharedPreferencesProvider.overrideWithValue(prefs)],
  );

  await AppInitializer.initialize(container);

  // Kick off automatic background sync in the background.
  container.read(backgroundSyncProvider).start();

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const ShopManagerApp(),
    ),
  );
}
