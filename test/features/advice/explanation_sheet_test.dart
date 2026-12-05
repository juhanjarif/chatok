import 'package:chatok/core/l10n/l10n_extension.dart';
import 'package:chatok/features/advice/data/repositories/mock_crop_repository.dart';
import 'package:chatok/features/advice/domain/entities/crop_recommendation.dart';
import 'package:chatok/features/advice/domain/services/explanation_service.dart';
import 'package:chatok/features/advice/presentation/providers/advice_providers.dart';
import 'package:chatok/features/advice/presentation/widgets/explanation_sheet.dart';
import 'package:chatok/features/alerts/domain/entities/climate_alert.dart';
import 'package:chatok/features/alerts/presentation/providers/alerts_providers.dart';
import 'package:chatok/features/fields/domain/entities/field.dart';
import 'package:chatok/features/soil/domain/entities/soil_reading.dart';
import 'package:chatok/features/weather/data/repositories/mock_weather_repository.dart';
import 'package:chatok/features/weather/domain/entities/weather_forecast.dart';
import 'package:chatok/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _date = DateTime(2026, 12, 5);

final _field = Field(
  id: 'test-field',
  name: 'Test field',
  boundary: const [],
  waterSource: WaterSource.rain,
  locationLabel: 'Savar, Dhaka',
  createdAt: _date,
);

final _reading = SoilReading(
  id: 'test-reading',
  fieldId: _field.id,
  ph: 6.5,
  ecDsPerM: 1.2,
  moisturePct: 32,
  temperatureC: 24,
  timestamp: _date,
  source: SoilSource.simulated,
);

final _crops = const MockCropRepository().allCrops().take(2).toList();

final _results = [
  CropRecommendation(crop: _crops[0], score: 85, factors: const []),
  CropRecommendation(crop: _crops[1], score: 82, factors: const []),
];

final _forecast = const MockWeatherRepository().forecastFor(
  fieldId: _field.id,
  locationLabel: _field.locationLabel,
);

Future<void> _openSheet(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  List<ClimateAlert> alerts = const [],
  List<CropRecommendation>? results,
  bool failExplanation = false,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        alertsForFieldProvider.overrideWith((ref, fieldId) {
          expect(fieldId, _field.id);
          return alerts;
        }),
        if (failExplanation)
          explanationServiceProvider.overrideWithValue(
            const _UnavailableExplanation(),
          ),
      ],
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => ExplanationSheet(
                  field: _field,
                  reading: _reading,
                  forecast: _forecast,
                  recommendations: results ?? _results,
                ),
              ),
              child: Text(context.l10n.explainResult),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byType(TextButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('compares real scores and shows actions from the field alert', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    await _openSheet(
      tester,
      alerts: [
        ClimateAlert(
          id: 'rain',
          fieldId: _field.id,
          type: ClimateAlertType.heavyRain,
          severity: AlertSeverity.high,
          start: _date,
          end: _date.add(const Duration(hours: 48)),
          metricValue: 80,
        ),
      ],
    );
    expect(find.textContaining('pH 6.5'), findsOneWidget);

    await tester.tap(find.text(l10n.explainNextSteps));
    await tester.pumpAndSettle();
    expect(find.text(l10n.explainPriorityAlert), findsOneWidget);
    expect(find.text(l10n.alertRainAction1), findsOneWidget);
    expect(find.text(l10n.explainCheckReading), findsOneWidget);

    await tester.tap(find.text(l10n.explainCompareCrops));
    await tester.pumpAndSettle();
    expect(find.textContaining('3 points higher'), findsOneWidget);
    expect(find.textContaining('85/100'), findsOneWidget);
    expect(find.textContaining('82/100'), findsOneWidget);
    expect(find.textContaining(l10n.plantingWindow), findsNWidgets(2));
  });

  testWidgets('shows the Bangla no-alert and one-crop cases', (tester) async {
    const locale = Locale('bn');
    final l10n = lookupAppLocalizations(locale);
    await _openSheet(tester, locale: locale, results: [_results.first]);
    expect(find.textContaining('pH ৬.৫'), findsOneWidget);

    await tester.tap(find.text(l10n.explainNextSteps));
    await tester.pumpAndSettle();
    expect(find.text(l10n.explainNoAlerts), findsOneWidget);

    await tester.tap(find.text(l10n.explainCompareCrops));
    await tester.pumpAndSettle();
    expect(find.text(l10n.explainNoComparison), findsOneWidget);
  });

  testWidgets('keeps the score visible if the explanation service fails', (
    tester,
  ) async {
    final l10n = lookupAppLocalizations(const Locale('en'));
    await _openSheet(tester, failExplanation: true);
    expect(find.text(l10n.aiFallbackNote), findsOneWidget);
    expect(find.textContaining('85/100'), findsOneWidget);

    await tester.tap(find.text(l10n.explainCompareCrops));
    await tester.pumpAndSettle();
    expect(find.textContaining('3 points higher'), findsOneWidget);
  });
}

class _UnavailableExplanation implements ExplanationService {
  const _UnavailableExplanation();

  @override
  Future<String> explain({
    required String fieldName,
    required SoilReading reading,
    required WeatherForecast forecast,
    required List<CropRecommendation> recommendations,
    required String languageCode,
  }) async {
    throw StateError('Unavailable');
  }
}
