import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/advice/presentation/pages/advice_page.dart';
import '../../features/advice/presentation/pages/crop_details_page.dart';
import '../../features/alerts/presentation/pages/alerts_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/presentation/pages/sign_up_page.dart';
import '../../features/fields/presentation/pages/field_details_page.dart';
import '../../features/fields/presentation/pages/field_editor_page.dart';
import '../../features/fields/presentation/pages/fields_page.dart';
import '../../features/more/presentation/pages/about_page.dart';
import '../../features/more/presentation/pages/more_page.dart';
import '../../features/onboarding/presentation/pages/language_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/planner/presentation/pages/planner_page.dart';
import '../../features/shell/presentation/main_shell.dart';
import '../../features/soil/presentation/pages/soil_test_page.dart';
import '../../features/splash/presentation/splash_page.dart';
import '../../features/subscriptions/presentation/pages/plans_page.dart';
import '../../features/whatif/presentation/pages/what_if_page.dart';
import '../l10n/l10n_extension.dart';
import '../theme/app_colors.dart';
import '../widgets/app_button.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/splash',
    debugLogDiagnostics: false,
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(
        path: '/language',
        builder: (context, state) => const LanguagePage(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),
      GoRoute(path: '/plans', builder: (context, state) => const PlansPage()),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: '/sign-up',
        builder: (context, state) => const SignUpPage(),
      ),
      GoRoute(
        path: '/planner',
        builder: (context, state) => const PlannerPage(),
      ),
      GoRoute(path: '/whatif', builder: (context, state) => const WhatIfPage()),
      GoRoute(path: '/about', builder: (context, state) => const AboutPage()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/fields',
                builder: (context, state) => const FieldsPage(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const FieldEditorPage(),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) =>
                        FieldDetailsPage(fieldId: state.pathParameters['id']!),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => FieldEditorPage(
                          fieldId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'soil',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) =>
                            SoilTestPage(fieldId: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/advice',
                builder: (context, state) => const AdvicePage(),
                routes: [
                  GoRoute(
                    path: ':cropId',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => CropDetailsPage(
                      cropId: state.pathParameters['cropId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/alerts',
                builder: (context, state) => const AlertsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/more',
                builder: (context, state) => const MorePage(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => const _RouteErrorPage(),
  );
});

class _RouteErrorPage extends StatelessWidget {
  const _RouteErrorPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.mist,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wrong_location_outlined,
                size: 48,
                color: AppColors.inkMuted,
              ),
              const SizedBox(height: 12),
              Text(
                context.l10n.pageNotFound,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              AppButton(
                label: context.l10n.backToFields,
                expand: false,
                onPressed: () => context.go('/fields'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
