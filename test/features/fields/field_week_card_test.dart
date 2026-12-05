import 'package:chatok/features/advice/data/repositories/mock_crop_repository.dart';
import 'package:chatok/features/advice/domain/entities/crop_recommendation.dart';
import 'package:chatok/features/advice/presentation/providers/advice_providers.dart';
import 'package:chatok/features/alerts/domain/entities/climate_alert.dart';
import 'package:chatok/features/alerts/presentation/providers/alerts_providers.dart';
import 'package:chatok/features/fields/data/repositories/mock_field_repository.dart';
import 'package:chatok/features/fields/presentation/pages/fields_page.dart';
import 'package:chatok/features/soil/presentation/providers/soil_providers.dart';
import 'package:chatok/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('the weekly actions and crop change with the selected plot', (
    tester,
  ) async {
    final crops = const MockCropRepository().allCrops();
    final fields = await tester.runAsync(
      () => MockFieldRepository().getFields(),
    );
    final north = fields!.first;
    final coast = fields[1];
    final alertStart = DateTime(2026, 12, 5);
    final l10n = lookupAppLocalizations(const Locale('en'));

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fieldRecommendationsProvider.overrideWith(
            (ref, fieldId) => [
              CropRecommendation(
                crop: fieldId == north.id ? crops.first : crops[1],
                score: fieldId == north.id ? 89 : 31,
                factors: const [],
              ),
            ],
          ),
          alertsForFieldProvider.overrideWith(
            (ref, id) => [
              if (id == north.id)
                ClimateAlert(
                  id: 'rain',
                  fieldId: north.id,
                  type: ClimateAlertType.heavyRain,
                  severity: AlertSeverity.high,
                  start: alertStart,
                  end: alertStart.add(const Duration(hours: 48)),
                  metricValue: 85,
                ),
            ],
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FieldsPage(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text(l10n.fieldWeekTitle), findsOneWidget);
    expect(find.text(l10n.alertRainAction1), findsOneWidget);
    expect(find.textContaining(crops.first.name.en), findsOneWidget);
    expect(find.text(l10n.explainDemoWeatherSoil), findsOneWidget);

    await tester.tap(find.text(coast.name).first);
    await tester.pumpAndSettle();
    expect(find.text(l10n.explainNoAlerts), findsOneWidget);
    expect(find.text(l10n.fieldWeekNoAlertAction), findsOneWidget);
    expect(
      find.text(l10n.fieldWeekRiskyCrop(crops[1].name.en)),
      findsOneWidget,
    );
    expect(find.text(l10n.alertRainAction1), findsNothing);
  });

  testWidgets('Bangla weekly card explains when a soil reading is needed', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('bn'));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [latestSoilReadingProvider.overrideWith((ref, id) => null)],
        child: const MaterialApp(
          locale: Locale('bn'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: FieldsPage(),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text(l10n.fieldWeekTitle), findsOneWidget);
    expect(find.text(l10n.fieldWeekReadingNeeded), findsOneWidget);
    expect(find.text(l10n.explainDemoForecast), findsOneWidget);
    expect(find.text(l10n.testSoil), findsOneWidget);
  });
}
