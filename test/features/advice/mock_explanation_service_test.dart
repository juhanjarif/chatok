import 'package:chatok/features/advice/data/repositories/mock_crop_repository.dart';
import 'package:chatok/features/advice/data/services/mock_explanation_service.dart';
import 'package:chatok/features/advice/domain/entities/crop_recommendation.dart';
import 'package:chatok/features/advice/domain/services/suitability_engine.dart';
import 'package:chatok/features/soil/domain/entities/soil_reading.dart';
import 'package:chatok/features/weather/data/repositories/mock_weather_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 4);
  final reading = SoilReading(
    id: 'reading-test',
    fieldId: 'field-north',
    ph: 6.8,
    ecDsPerM: 1.2,
    moisturePct: 32,
    temperatureC: 24,
    timestamp: now,
    source: SoilSource.manual,
  );
  final forecast = const MockWeatherRepository().forecastFor(
    fieldId: 'field-north',
    locationLabel: 'Savar',
  );
  final ranking = const SuitabilityEngine().rank(
    crops: const MockCropRepository().allCrops(),
    reading: reading,
    forecast: forecast,
    now: now,
  );

  Future<String> explain(
    String language,
    List<CropRecommendation> recommendations,
  ) => const MockExplanationService().explain(
    fieldName: 'Plot 1',
    reading: reading,
    forecast: forecast,
    recommendations: recommendations,
    languageCode: language,
  );

  testWidgets('explanation follows the selected language and digit format', (
    tester,
  ) async {
    final en = explain('en', ranking);
    final bn = explain('bn', ranking);
    await tester.pump(const Duration(milliseconds: 1300));
    expect(await en, contains('pH 6.8, salinity of 1.2 dS/m'));
    expect(await en, contains('The next best option is'));
    expect(await bn, contains('Plot 1 জমির'));
    expect(await bn, contains('pH ৬.৮, লবণাক্ততা ১.২ dS/m'));
    expect(await bn, contains('/১০০'));
    expect(await bn, contains('এর পরের উপযোগী ফসল'));
  });

  testWidgets('missing optional paragraphs and empty ranking read cleanly', (
    tester,
  ) async {
    final only = CropRecommendation(
      crop: ranking.first.crop,
      score: ranking.first.score,
      factors: const [],
    );
    final one = explain('bn', [only]);
    final empty = explain('bn', []);
    await tester.pump(const Duration(milliseconds: 1300));
    expect(await one, isNot(contains('যে বিষয়টি খেয়াল রাখবেন')));
    expect(await one, isNot(contains('এর পরের উপযোগী ফসল')));
    expect(await empty, contains('পরিস্থিতি পরীক্ষায়'));
  });
}
