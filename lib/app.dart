import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/l10n/locale_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_viewport.dart';
import 'l10n/generated/app_localizations.dart';

class ChatokApp extends ConsumerWidget {
  const ChatokApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: router,
      builder: (context, child) => _RoutedViewport(
        router: router,
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}

class _RoutedViewport extends StatefulWidget {
  const _RoutedViewport({required this.router, required this.child});

  final GoRouter router;
  final Widget child;

  @override
  State<_RoutedViewport> createState() => _RoutedViewportState();
}

class _RoutedViewportState extends State<_RoutedViewport> {
  late bool _showsPlans;

  bool get _onPlansRoute {
    final routes = widget.router.routerDelegate.currentConfiguration;
    return routes.isNotEmpty && routes.last.matchedLocation == '/plans';
  }

  @override
  void initState() {
    super.initState();
    _showsPlans = _onPlansRoute;
    widget.router.routerDelegate.addListener(_onRouteChanged);
  }

  @override
  void didUpdateWidget(_RoutedViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.router != oldWidget.router) {
      oldWidget.router.routerDelegate.removeListener(_onRouteChanged);
      _showsPlans = _onPlansRoute;
      widget.router.routerDelegate.addListener(_onRouteChanged);
    }
  }

  void _onRouteChanged() {
    if (_showsPlans == _onPlansRoute) return;
    // The delegate can notify while the navigator is building.
    scheduleMicrotask(() {
      if (!mounted || _showsPlans == _onPlansRoute) return;
      setState(() => _showsPlans = _onPlansRoute);
    });
  }

  @override
  void dispose() {
    widget.router.routerDelegate.removeListener(_onRouteChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AppViewport(frameWidth: _showsPlans ? 1180 : 460, child: widget.child);
}
