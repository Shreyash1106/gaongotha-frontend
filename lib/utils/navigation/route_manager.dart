import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../constants/local_storage_key_strings.dart';
import '../misc/logger_service.dart';
import '../service/app_state_service.dart';
import 'app_routes.dart';
import 'modules/auth_routes.dart';

import 'modules/main_routes.dart';
import 'route_config.dart';

/// Main application router
/// This class orchestrates all route modules and provides centralized routing configuration
class AppRouter {
  late AppStateService appStateService;

  AppRouter(this.appStateService);

  /// All route modules registered in the application
  /// Add new modules here as your app grows
  late final List<RouteModule> _modules = [
    AuthRouteModule(),
    MainRoutesModel(),
    // CandidateRouteModule(),
  ];

  /// Get all routes from all modules
  List<RouteBase> get _allRoutes {
    final routes = <RouteBase>[];

    // Add all module routes
    for (final module in _modules) {
      routes.addAll(module.routes);
    }

    return routes;
  }

  /// Main GoRouter instance
  late final GoRouter router = GoRouter(
    navigatorKey: LocalStorageKeyStrings.appNavKey,
    initialLocation: AppRoutes.root,
    debugLogDiagnostics: true,
    routerNeglect: true,
    refreshListenable: appStateService,
    redirect: _handleRedirect,
    routes: _allRoutes,
    errorBuilder: _errorBuilder,
  );

  /// Global static navigation helpers
  static BuildContext? get navContext => LocalStorageKeyStrings.appNavKey.currentContext;

  static void go(String location, {Object? extra}) {
    navContext?.go(location, extra: extra);
  }

  static void push(String location, {Object? extra}) {
    navContext?.push(location, extra: extra);
  }

  static void pop() {
    if (navContext != null && navContext!.canPop()) {
      navContext!.pop();
    }
  }

  static bool canPop() {
    return navContext?.canPop() ?? false;
  }

  /// Global redirect handler for authentication and authorization

  String? _handleRedirect(BuildContext context, GoRouterState state) {
    final rawPath = state.matchedLocation.isNotEmpty && state.matchedLocation != '/'
        ? state.matchedLocation
        : (state.uri.path != '/' && state.uri.path.isNotEmpty
            ? state.uri.path
            : (state.uri.fragment.isNotEmpty
                ? (state.uri.fragment.startsWith('/') ? state.uri.fragment : '/${state.uri.fragment}')
                : '/'));
    final currentPath = rawPath.split('?').first;
    final isLoggedIn = appStateService.isLoggedIn;

    // Handle deep links with host instead of path (e.g., baapdealer://payment-redirect)
    if (state.uri.scheme == 'baapdealer' &&
        state.uri.host == 'payment-redirect') {
      return AuthRoutes.payment;
    }

    final requiresAuth = AppRoutes.requiresAuth(currentPath);
    if (!isLoggedIn && requiresAuth) {
      return AuthRoutes.onboarding;
    }

    if (isLoggedIn) {
      // Redirect away from auth/splash screens to role-appropriate home
      if (currentPath == '/' ||
          currentPath == AuthRoutes.onboarding ||
          currentPath == AuthRoutes.signin ||
          currentPath == AuthRoutes.buyerSignIn ||
          currentPath == AuthRoutes.partnerSignIn ||
          currentPath == AuthRoutes.splash) {
        return AppRoutes.getRoleBasedHomeRoute();
      }

      final targetRoleRoute = AppRoutes.getRoleBasedHomeRoute();

      // If admin lands on /home, push them to /admin-dashboard
      if (currentPath == AppRoutes.home && targetRoleRoute == AppRoutes.adminDashboard) {
        return AppRoutes.adminDashboard;
      }

      // If a non-admin tries to access /admin-dashboard, push them to /home
      if (currentPath == AppRoutes.adminDashboard && targetRoleRoute != AppRoutes.adminDashboard) {
        return AppRoutes.home;
      }

      if (currentPath == AppRoutes.home && targetRoleRoute != AppRoutes.home) {
        return targetRoleRoute;
      }
    }

    return null;
  }


   Widget _errorBuilder(BuildContext context, GoRouterState state) {
    return Scaffold(
      appBar: AppBar(title: const Text('Error')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(state.uri.path, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AuthRoutes.home),
              child: const Text('Go to Home'),
            ),
          ],
        ),
      ),
    );
  }

   Map<String, dynamic> getRouteInfo() {
    return {
      'total_modules': _modules.length,
      'modules': _modules.map((m) => m.moduleName).toList(),
      'total_routes': _allRoutes.length,
      'auth_free_routes': AppRoutes.authFreeRoutes.length,
    };
  }

  void printRouteTree() {
    LoggerService.log('=== Route Tree ===');
    LoggerService.log('Total Modules: ${_modules.length}');
    for (final module in _modules) {
      LoggerService.log('\n${module.moduleName}:');
      for (final route in module.routes) {
        if (route is GoRoute) {
          LoggerService.log('  - ${route.path}');
        } else if (route is ShellRoute) {
          LoggerService.log(
            '  - ShellRoute (wrapping ${route.routes.length} routes)',
          );
        }
      }
    }
    LoggerService.log('\nTotal Routes: ${_allRoutes.length}');
    LoggerService.log('==================');
  }
}

/// Legacy transition helper for backward compatibility
@Deprecated('Use RouteTransitions.fade() instead')
CustomTransitionPage<dynamic> hcCustomTransitionPage(Widget widget) {
  return RouteTransitions.fade(widget);
}
