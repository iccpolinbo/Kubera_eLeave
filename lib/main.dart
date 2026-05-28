import 'package:flutter/material.dart';
import 'package:kubera_eleave/routing/app_router.dart';
import 'package:kubera_eleave/routing/app_routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRouter.generateRoute,
      // ── Zero-animation page transitions ──────────────────────────────────
      // Prevents background/nav-bar flash when navigating between pages.
      theme: ThemeData(
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: _NoTransitionBuilder(),
            TargetPlatform.iOS:     _NoTransitionBuilder(),
            TargetPlatform.fuchsia: _NoTransitionBuilder(),
            TargetPlatform.linux:   _NoTransitionBuilder(),
            TargetPlatform.macOS:   _NoTransitionBuilder(),
            TargetPlatform.windows: _NoTransitionBuilder(),
          },
        ),
      ),
    );
  }
}

/// Instantly switches pages — no slide, no fade, no background flash.
class _NoTransitionBuilder extends PageTransitionsBuilder {
  const _NoTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}

