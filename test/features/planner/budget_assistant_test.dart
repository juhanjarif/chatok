import 'package:chatok/core/l10n/bilingual_text.dart';
import 'package:chatok/features/advice/data/repositories/mock_crop_repository.dart';
import 'package:chatok/features/advice/domain/entities/crop.dart';
import 'package:chatok/features/advice/domain/services/suitability_engine.dart';
import 'package:chatok/features/planner/domain/entities/planner_option.dart';
import 'package:chatok/features/planner/domain/services/budget_choices.dart';
import 'package:chatok/features/planner/domain/services/planner_engine.dart';
import 'package:chatok/features/planner/presentation/pages/planner_page.dart';
import 'package:chatok/features/planner/presentation/providers/planner_providers.dart';
import 'package:chatok/features/soil/domain/entities/soil_reading.dart';
import 'package:chatok/features/weather/domain/entities/weather_forecast.dart';
import 'package:chatok/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _crops = const MockCropRepository().allCrops();

PlannerOption _option(
  int index, {
  required int cost,
  required int profit,
  int score = 80,
  int? highCost,
}) => PlannerOption(
  crop: _crops[index],
  fitScore: score,
  costLow: cost - 100,
  costLikely: cost,
  costHigh: highCost ?? cost + 100,
  incomeLow: cost + profit - 100,
  incomeLikely: cost + profit,
  incomeHigh: cost + profit + 100,
  climateRisk: const BilingualText(
    'Heavy rain could waterlog the plot.',
    'ভারী বৃষ্টিতে জমিতে পানি জমতে পারে।',
  ),
);

final _options = [
  _option(0, cost: 4100, profit: 500, highCost: 5200),
  _option(1, cost: 4900, profit: 1300, highCost: 5400),
];

class _FixturePlanner extends PlannerEngine {
  const _FixturePlanner() : super(const SuitabilityEngine());

  @override
  List<PlannerOption> plan({
    required List<Crop> crops,
    required PlannerInput input,
    required SoilReading reading,
    required WeatherForecast forecast,
  }) => _options.where((option) => option.costLikely <= input.budget).toList();
}

void main() {
  test('compares cost and profit independently and prefers fit on ties', () {
    final tie = _option(2, cost: 4100, profit: 1300, score: 90);
    final comparison = compareBudgetOptions([..._options, tie])!;
    expect(comparison.lowestCost, same(tie));
    expect(comparison.highestProfit, same(tie));

    final differentChoices = compareBudgetOptions(_options)!;
    expect(differentChoices.lowestCost, same(_options.first));
    expect(differentChoices.highestProfit, same(_options.last));
    expect(compareBudgetOptions(const []), isNull);
  });

  testWidgets('answers in Bangla and clears results after a budget edit', (
    tester,
  ) async {
    const locale = Locale('bn');
    final l10n = lookupAppLocalizations(locale);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          plannerEngineProvider.overrideWithValue(const _FixturePlanner()),
        ],
        child: const MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: PlannerPage(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    final verticalScroll = find
        .byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        )
        .first;
    await tester.enterText(find.byType(TextFormField).first, '১০');
    await tester.enterText(find.byType(TextFormField).last, '৫০০০');
    final compare = find.text(l10n.budgetAssistantSubmit);
    await tester.ensureVisible(compare);
    await tester.tap(compare);
    await tester.pumpAndSettle();

    expect(find.text(l10n.budgetAssistantFound(2)), findsOneWidget);
    expect(find.text(l10n.budgetAssistantLowestCost), findsOneWidget);
    expect(find.text(l10n.budgetAssistantHighestProfit), findsOneWidget);
    expect(find.textContaining('৫,০০০'), findsWidgets);
    expect(find.textContaining('আপনার বাজেট ছাড়িয়ে'), findsNWidgets(2));

    final budgetLabel = find.text('${l10n.budget} (৳)');
    await tester.scrollUntilVisible(
      budgetLabel,
      -280,
      scrollable: verticalScroll,
    );
    await tester.enterText(find.byType(TextFormField).last, '১০০');
    await tester.pumpAndSettle();
    expect(find.text(l10n.budgetAssistantReply), findsNothing);

    await tester.ensureVisible(compare);
    await tester.tap(compare);
    await tester.pumpAndSettle();
    expect(find.text(l10n.budgetAssistantNoMatch), findsOneWidget);
    expect(find.text(l10n.budgetAssistantHighestProfit), findsNothing);
  });
}
