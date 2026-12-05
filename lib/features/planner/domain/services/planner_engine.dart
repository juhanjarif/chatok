import '../../../../core/l10n/bilingual_text.dart';
import '../../../advice/domain/entities/crop.dart';
import '../../../advice/domain/services/suitability_engine.dart';
import '../../../fields/domain/entities/field.dart';
import '../../../soil/domain/entities/soil_reading.dart';
import '../../../weather/domain/entities/weather_forecast.dart';
import '../entities/planner_option.dart';

/// Uses the same suitability rules as crop advice. Only the short-duration,
/// upcoming-window and water/budget filters are planner specific.
class PlannerEngine {
  const PlannerEngine(this._suitability);

  final SuitabilityEngine _suitability;

  List<PlannerOption> plan({
    required List<Crop> crops,
    required PlannerInput input,
    required SoilReading reading,
    required WeatherForecast forecast,
  }) {
    final options = <PlannerOption>[];

    for (final crop in crops) {
      if (crop.durationDays > 100) continue;
      if (!_isUpcoming(crop, input.now)) continue;
      if (!_waterFits(crop, input.water)) continue;

      final recommendation = _suitability.scoreCrop(
        crop: crop,
        reading: reading,
        forecast: forecast,
      );
      if (recommendation.score < 25) continue;

      final costLikely =
          (crop.economics.costPerDecimal.likely * input.areaDecimals).round();
      if (costLikely > input.budget) continue;

      options.add(
        PlannerOption(
          crop: crop,
          fitScore: recommendation.score,
          costLow: (crop.economics.costPerDecimal.low * input.areaDecimals)
              .round(),
          costLikely: costLikely,
          costHigh: (crop.economics.costPerDecimal.high * input.areaDecimals)
              .round(),
          incomeLow: (crop.economics.incomePerDecimal.low * input.areaDecimals)
              .round(),
          incomeLikely:
              (crop.economics.incomePerDecimal.likely * input.areaDecimals)
                  .round(),
          incomeHigh:
              (crop.economics.incomePerDecimal.high * input.areaDecimals)
                  .round(),
          climateRisk: _climateRisk(crop, reading, forecast, input.water),
        ),
      );
    }

    options.sort((a, b) {
      final byFit = b.fitScore.compareTo(a.fitScore);
      if (byFit != 0) return byFit;
      return b.likelyProfit.compareTo(a.likelyProfit);
    });
    return options;
  }

  bool _isUpcoming(Crop crop, DateTime now) {
    for (var offset = 0; offset < 4; offset++) {
      final month = DateTime(now.year, now.month + offset).month;
      if (crop.plantingMonths.contains(month)) return true;
    }
    return false;
  }

  bool _waterFits(Crop crop, WaterSource water) {
    return switch (water) {
      WaterSource.none => crop.requirements.droughtSensitivity <= 0.45,
      WaterSource.rain => crop.requirements.droughtSensitivity <= 0.68,
      WaterSource.irrigation => true,
      WaterSource.both => true,
    };
  }

  BilingualText _climateRisk(
    Crop crop,
    SoilReading reading,
    WeatherForecast forecast,
    WaterSource water,
  ) {
    final totalRain = forecast.days.fold<double>(
      0,
      (sum, day) => sum + day.rainfallMm,
    );

    if (reading.ecDsPerM > crop.requirements.ecMax * 0.75) {
      return const BilingualText(
        'Salinity is close to this crop\'s tolerance.',
        'লবণাক্ততা এই ফসলের সহনসীমার কাছাকাছি।',
      );
    }
    if (totalRain > 120 && crop.requirements.floodSensitivity > 0.6) {
      return const BilingualText(
        'Heavy rain could waterlog the plot.',
        'ভারী বৃষ্টিতে জমি জলাবদ্ধ হতে পারে।',
      );
    }
    if (totalRain < 10 && crop.requirements.droughtSensitivity > 0.5) {
      return const BilingualText(
        'Dry weather may make it harder for seedlings to grow.',
        'শুষ্ক আবহাওয়ায় চারা বেড়ে উঠতে সমস্যা হতে পারে।',
      );
    }
    if (water == WaterSource.none && crop.requirements.moistureMin > 20) {
      return const BilingualText(
        'Needs careful water management.',
        'সতর্ক পানি ব্যবস্থাপনা প্রয়োজন।',
      );
    }
    return const BilingualText(
      'Weather risk is moderate this season.',
      'এই মৌসুমে আবহাওয়ার ঝুঁকি মাঝারি।',
    );
  }
}
