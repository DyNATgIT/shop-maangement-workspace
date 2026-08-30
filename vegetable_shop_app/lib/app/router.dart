import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/billing/billing_screen.dart';
import '../features/customers/customers_screen.dart';
import '../features/dashboard/dashboard_screen.dart';
import '../features/inventory/inventory_screen.dart';
import '../features/more/more_screen.dart';
import '../features/more/purchases_screen.dart';
import '../features/more/reports_screen.dart';
import '../features/more/settings_screen.dart';
import 'app_shell.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _homeKey = GlobalKey<NavigatorState>();
final _billingKey = GlobalKey<NavigatorState>();
final _customersKey = GlobalKey<NavigatorState>();
final _inventoryKey = GlobalKey<NavigatorState>();
final _moreKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/home',
  routes: <RouteBase>[
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => AppShell(shell: navigationShell),
      branches: <StatefulShellBranch>[
        StatefulShellBranch(
          navigatorKey: _homeKey,
          routes: <RouteBase>[
            GoRoute(
              path: '/home',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _billingKey,
          routes: <RouteBase>[
            GoRoute(
              path: '/billing',
              builder: (context, state) => const BillingScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _customersKey,
          routes: <RouteBase>[
            GoRoute(
              path: '/customers',
              builder: (context, state) => const CustomersScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _inventoryKey,
          routes: <RouteBase>[
            GoRoute(
              path: '/inventory',
              builder: (context, state) => const InventoryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _moreKey,
          routes: <RouteBase>[
            GoRoute(
              path: '/more',
              builder: (context, state) => const MoreScreen(),
              routes: <RouteBase>[
                GoRoute(
                  path: 'settings',
                  builder: (context, state) => const SettingsScreen(),
                ),
                GoRoute(
                  path: 'purchases',
                  builder: (context, state) => const PurchasesScreen(),
                ),
                GoRoute(
                  path: 'reports',
                  builder: (context, state) => const ReportsScreen(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);


