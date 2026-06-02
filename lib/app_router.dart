import 'dart:async';

import 'package:fin_tracker/ccomponents/main_navigation_container.dart';
import 'package:fin_tracker/session/app_session_cubit.dart';
import 'package:fin_tracker/ui/add_operation_screen.dart';
import 'package:fin_tracker/ui/code_enter_page.dart';
import 'package:fin_tracker/ui/filters_page.dart';
import 'package:fin_tracker/ui/history_page.dart';
import 'package:fin_tracker/ui/registartion_page.dart';
import 'package:fin_tracker/ui/settings_page.dart';
import 'package:fin_tracker/ui/splash_page.dart';
import 'package:fin_tracker/ui/statistic_page.dart';
import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';

class AppRouter {
  final AppSessionCubit appSessionCubit;

  AppRouter(this.appSessionCubit);

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(appSessionCubit.stream),
    redirect: (_, state) {
      final session = appSessionCubit.state;
      final location = state.matchedLocation;
      final isSplash = location == '/splash';
      final isRegister = location == '/register';
      final isAuth = location == '/code_enter_page';

      if (isSplash) return null;

      if (session.isFirstRun) {
        return isRegister ? null : '/register';
      }

      if (!session.isUnlocked) {
        return isAuth ? null : '/code_enter_page';
      }

      if (session.isUnlocked && (isRegister || isAuth)) {
        return '/main_navigation_container';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegistrationPage(),
      ),
      GoRoute(
        path: '/code_enter_page',
        builder: (context, state) => const CodEnterPage(),
      ),
      GoRoute(
        path: '/main_navigation_container',
        builder: (context, state) => const MainNavigationContainer(),
      ),
      GoRoute(
        path: '/add_operation',
        builder: (context, state) => const AddOperationScreen(),
      ),
      GoRoute(
        path: '/filters_page',
        builder: (context, state) => const FiltersPage(),
      ),
      GoRoute(
        path: '/history_page',
        builder: (context, state) => const HistoryPage(),
      ),
      GoRoute(
        path: '/statistic_page',
        builder: (context, state) => const StatisticPage(),
      ),
      GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
    ],
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
