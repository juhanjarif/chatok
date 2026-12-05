import 'package:chatok/app.dart';
import 'package:chatok/core/l10n/locale_controller.dart';
import 'package:chatok/core/router/app_router.dart';
import 'package:chatok/core/utils/formatters.dart';
import 'package:chatok/core/widgets/app_card.dart';
import 'package:chatok/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _start(WidgetTester tester) async {
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [languagePreferencesProvider.overrideWithValue(preferences)],
      child: const ChatokApp(),
    ),
  );
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(ChatokApp)));
}

Future<void> _restart(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpAndSettle();
  final preferences = await SharedPreferences.getInstance();
  await preferences.reload();
  await _start(tester);
}

void main() {
  setUpAll(() async {
    final font = FontLoader('HindSiliguri');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      font.addFont(rootBundle.load('assets/fonts/HindSiliguri-$weight.ttf'));
    }
    await font.load();
  });

  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('switches both ways and restores both choices after restart', (
    tester,
  ) async {
    final en = lookupAppLocalizations(const Locale('en'));
    final bn = lookupAppLocalizations(const Locale('bn'));
    await _start(tester);
    expect(find.text(en.chooseLanguage), findsOneWidget);
    expect(find.text(en.appTagline), findsOneWidget);
    expect(find.text(bn.appTagline), findsOneWidget);

    await tester.tap(find.text(bn.bangla));
    await tester.pump();
    expect(find.text(bn.chooseLanguage), findsOneWidget);
    await _restart(tester);
    expect(find.text(bn.chooseLanguage), findsOneWidget);

    await tester.tap(find.text(en.english));
    await tester.pump();
    expect(find.text(en.chooseLanguage), findsOneWidget);
    await _restart(tester);
    expect(find.text(en.chooseLanguage), findsOneWidget);
  });

  for (final saved in ['unknown-locale', 42]) {
    testWidgets('invalid saved locale ($saved) falls back to English', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({languagePreferenceKey: saved});
      final container = await _start(tester);
      expect(container.read(localeProvider), const Locale('en'));
    });
  }

  testWidgets('invalid routes show localized errors without internal details', (
    tester,
  ) async {
    final container = await _start(tester);
    container.read(routerProvider).go('/missing-route');
    await tester.pumpAndSettle();
    expect(find.text('Page not found'), findsOneWidget);
    expect(find.text('Back to fields'), findsOneWidget);

    await container.read(localeProvider.notifier).setLanguageCode('bn');
    await tester.pumpAndSettle();
    expect(find.text('পাতাটি পাওয়া যায়নি'), findsOneWidget);
    expect(find.text('জমির তালিকায় ফিরুন'), findsOneWidget);
    expect(find.textContaining('/missing-route'), findsNothing);
  });

  testWidgets('language selection fits a narrow phone at 200% text size', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({languagePreferenceKey: 'bn'});
    await _start(tester);
    expect(find.text('আপনার ভাষা বেছে নিন'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding shows plans after the existing feature slides', (
    tester,
  ) async {
    final container = await _start(tester);
    final router = container.read(routerProvider);
    final l10n = lookupAppLocalizations(const Locale('en'));

    router.go('/onboarding');
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingTitle1), findsOneWidget);
    expect(find.text(l10n.viewPlans), findsNothing);
    await tester.tap(find.text(l10n.next));
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingTitle2), findsOneWidget);
    await tester.tap(find.text(l10n.next));
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingTitle3), findsOneWidget);
    expect(find.text(l10n.getStarted), findsOneWidget);

    await tester.tap(find.text(l10n.viewPlans));
    await tester.pumpAndSettle();
    expect(find.text(l10n.plansTitle), findsOneWidget);

    await tester.tap(find.byTooltip(l10n.back));
    await tester.pumpAndSettle();
    expect(find.text(l10n.onboardingTitle3), findsOneWidget);
    await tester.tap(find.text(l10n.getStarted));
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/sign-in');
  });

  testWidgets('all prices and roadmap labels are shown without a paywall', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 950);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final container = await _start(tester);
    final router = container.read(routerProvider);
    final l10n = lookupAppLocalizations(const Locale('en'));
    router.go('/more');
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.plansTitle));
    await tester.pumpAndSettle();
    expect(find.text('৳0/month'), findsOneWidget);
    expect(find.text(l10n.planCropSuggestions), findsOneWidget);
    expect(find.text(l10n.plansPreviewNote), findsOneWidget);

    Offset startOfCard(String title) => tester.getTopLeft(
      find.ancestor(of: find.text(title), matching: find.byType(AppCard)),
    );
    final free = startOfCard(l10n.planFree);
    final plus = startOfCard(l10n.planPlus);
    final premium = startOfCard(l10n.planPremium);
    expect([plus.dy, premium.dy], [free.dy, free.dy]);
    expect(plus.dx, greaterThan(free.dx));
    expect(premium.dx, inExclusiveRange(plus.dx, 1280));
    expect(find.text(l10n.planPremium).hitTestable(), findsOneWidget);

    final upgrade = find.widgetWithText(FilledButton, l10n.planUpgradePlus);
    await tester.pumpAndSettle();
    expect(find.text('৳99/month'), findsOneWidget);
    expect(find.text('৳999/year'), findsOneWidget);
    expect(find.text(l10n.planRecommended), findsOneWidget);
    await tester.tap(upgrade);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text(l10n.planPlusPreviewBody), findsOneWidget);
    await tester.tap(find.text(l10n.close));
    await tester.pumpAndSettle();

    final premiumAction = find.widgetWithText(FilledButton, l10n.comingSoon);
    expect(tester.widget<FilledButton>(premiumAction).onPressed, isNull);
    expect(find.text('৳249/month'), findsOneWidget);
    expect(find.text('৳2,490/year'), findsOneWidget);
    expect(find.text(l10n.planSatelliteMonitoring), findsOneWidget);

    router.go('/plans');
    await tester.pumpAndSettle();
    final freeAction = find.widgetWithText(FilledButton, l10n.getStarted);
    await tester.tap(freeAction);
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/sign-in');
  });

  testWidgets('plans switch to Bangla and fit a narrow screen at 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 720);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final container = await _start(tester);
    container.read(routerProvider).go('/plans');
    await tester.pumpAndSettle();
    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();
    final bn = lookupAppLocalizations(const Locale('bn'));
    expect(find.text(bn.plansTitle), findsOneWidget);
    expect(find.text('৳০/মাস'), findsOneWidget);

    final horizontal = find.byWidgetPredicate(
      (widget) =>
          widget is Scrollable && widget.axisDirection == AxisDirection.right,
    );
    final horizontalPosition = tester
        .state<ScrollableState>(horizontal)
        .position;

    final unlimited = find.text(bn.planUnlimitedLandPlanning);
    expect(unlimited.hitTestable(), findsNothing);
    await tester.ensureVisible(unlimited);
    await tester.pumpAndSettle();
    expect(unlimited.hitTestable(), findsOneWidget);
    expect(horizontalPosition.pixels, greaterThan(0));
    expect(find.text('৳৯৯৯/বছর'), findsOneWidget);

    final reports = find.text(bn.planFarmReports);
    await tester.ensureVisible(reports);
    await tester.pumpAndSettle();
    expect(reports.hitTestable(), findsOneWidget);
    expect(find.text('৳২,৪৯০/বছর'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('main routes render key Bangla copy and bilingual crop data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({languagePreferenceKey: 'bn'});
    final container = await _start(tester);
    final router = container.read(routerProvider);
    final bn = lookupAppLocalizations(const Locale('bn'));

    for (final (path, label) in [
      ('/onboarding', bn.onboardingTitle1),
      ('/sign-in', bn.signIn),
      ('/sign-up', bn.createAccount),
      ('/fields', bn.fieldWeekTitle),
      ('/fields/field-north', bn.fieldDetails),
      ('/fields/new', bn.addField),
      ('/fields/field-north/edit', bn.editField),
      ('/fields/field-north/soil', bn.soilTestTitle),
      ('/advice', bn.navAdvice),
      ('/advice/crop-mustard', 'সরিষা'),
      ('/alerts', bn.navAlerts),
      ('/more', bn.navMore),
      ('/about', bn.about),
      ('/planner', bn.plannerTitle),
      ('/whatif', bn.whatIfTitle),
    ]) {
      router.go(path);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text(label), findsWidgets, reason: path);
      expect(tester.takeException(), isNull, reason: path);
    }

    router.go('/fields');
    await tester.pumpAndSettle();
    expect(find.text(bn.demoNorthPaddy), findsWidgets);
    expect(find.text('North paddy'), findsNothing);
    final fieldList = find.text(bn.myFields);
    await tester.scrollUntilVisible(
      fieldList,
      320,
      scrollable: find
          .byWidgetPredicate(
            (widget) =>
                widget is Scrollable &&
                widget.axisDirection == AxisDirection.down,
          )
          .first,
    );
    final context = tester.element(fieldList.first);
    expect(AppFormatters.number(context, 6.5, digits: 1), '৬.৫');
    expect(AppFormatters.money(context, 500), contains('৫০০'));
    expect(
      AppFormatters.shortDate(context, DateTime(2026, 12, 5)),
      contains('৫'),
    );

    router.go('/advice/crop-mustard');
    await tester.pumpAndSettle();
    await container.read(localeProvider.notifier).setLanguageCode('en');
    await tester.pumpAndSettle();
    expect(find.text('Mustard'), findsWidgets);
    expect(find.text('সরিষা'), findsNothing);
  });
}
