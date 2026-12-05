import '../../../../core/l10n/bilingual_text.dart';
import '../../../../core/utils/bengali_digits.dart';
import '../../../soil/domain/entities/soil_reading.dart';
import '../../../weather/domain/entities/weather_forecast.dart';
import '../entities/crop.dart';
import '../entities/crop_recommendation.dart';
import '../entities/scenario.dart';

/// Transparent, deterministic rule engine. AI never changes these rankings;
/// it only explains them.
class SuitabilityEngine {
  const SuitabilityEngine();

  bool isEligible(Crop crop, DateTime now) {
    final nextMonth = DateTime(now.year, now.month + 1).month;
    return crop.plantingMonths.contains(now.month) ||
        crop.plantingMonths.contains(nextMonth);
  }

  List<CropRecommendation> rank({
    required List<Crop> crops,
    required SoilReading reading,
    required WeatherForecast forecast,
    required DateTime now,
    ScenarioOverrides overrides = const ScenarioOverrides(),
  }) {
    final recommendations = <CropRecommendation>[];
    for (final crop in crops) {
      if (!isEligible(crop, now)) continue;
      recommendations.add(
        _score(
          crop: crop,
          reading: reading,
          forecast: forecast,
          overrides: overrides,
        ),
      );
    }
    recommendations.sort((a, b) {
      final byScore = b.score.compareTo(a.score);
      if (byScore != 0) return byScore;
      return a.crop.name.en.compareTo(b.crop.name.en);
    });
    return recommendations;
  }

  CropRecommendation scoreCrop({
    required Crop crop,
    required SoilReading reading,
    required WeatherForecast forecast,
    ScenarioOverrides overrides = const ScenarioOverrides(),
  }) {
    return _score(
      crop: crop,
      reading: reading,
      forecast: forecast,
      overrides: overrides,
    );
  }

  CropRecommendation _score({
    required Crop crop,
    required SoilReading reading,
    required WeatherForecast forecast,
    required ScenarioOverrides overrides,
  }) {
    final requirements = crop.requirements;
    final factors = <ScoreFactor>[];
    var score = 92;

    void praise(BilingualText message) {
      factors.add(ScoreFactor(message: message, impact: FactorImpact.positive));
    }

    void penalize(int penalty, BilingualText message) {
      score -= penalty;
      factors.add(
        ScoreFactor(
          message: message,
          impact: FactorImpact.negative,
          points: -penalty,
        ),
      );
    }

    final ph = reading.ph;
    if (ph >= requirements.phMin && ph <= requirements.phMax) {
      praise(
        _text(
          'pH ${_f1(ph)} is within the crop\'s '
              '${_f1(requirements.phMin)}–${_f1(requirements.phMax)} range.',
          'pH ${_f1(ph)} ফসলের ${_f1(requirements.phMin)}–${_f1(requirements.phMax)} পরিসরের মধ্যে।',
        ),
      );
    } else {
      final below = ph < requirements.phMin;
      final distance = below
          ? requirements.phMin - ph
          : ph - requirements.phMax;
      final penalty = (12 + distance * 10).round().clamp(10, 32);
      penalize(
        penalty,
        _text(
          below
              ? 'pH ${_f1(ph)} is below the crop\'s '
                    '${_f1(requirements.phMin)} minimum.'
              : 'pH ${_f1(ph)} is above the crop\'s '
                    '${_f1(requirements.phMax)} maximum.',
          below
              ? 'pH ${_f1(ph)} ফসলের সর্বনিম্ন ${_f1(requirements.phMin)}-এর নিচে।'
              : 'pH ${_f1(ph)} ফসলের সর্বোচ্চ ${_f1(requirements.phMax)}-এর উপরে।',
        ),
      );
    }

    final ec = overrides.salinityEc ?? reading.ecDsPerM;
    if (ec <= requirements.ecMax) {
      praise(
        _text(
          'Salinity ${_f1(ec)} dS/m is within the crop\'s '
              '${_f1(requirements.ecMax)} dS/m tolerance.',
          'লবণাক্ততা ${_f1(ec)} dS/m ফসলের '
              '${_f1(requirements.ecMax)} dS/m সহনসীমার মধ্যে।',
        ),
      );
    } else {
      final ratio = ec / requirements.ecMax;
      final penalty = (35 + (ratio - 1) * 10).round().clamp(35, 55);
      penalize(
        penalty,
        _text(
          'Salinity ${_f1(ec)} dS/m is far above the crop\'s '
              '${_f1(requirements.ecMax)} dS/m tolerance.',
          'লবণাক্ততা ${_f1(ec)} dS/m ফসলের '
              '${_f1(requirements.ecMax)} dS/m সহনসীমার অনেক বেশি।',
        ),
      );
    }

    final moisture = reading.moisturePct;
    if (moisture < requirements.moistureMin) {
      final penalty = (10 + (requirements.moistureMin - moisture) * 0.8)
          .round()
          .clamp(6, 30);
      penalize(
        penalty,
        _text(
          'Soil moisture ${_f0(moisture)}% is drier than this crop prefers '
              '(${_f0(requirements.moistureMin)}–${_f0(requirements.moistureMax)}%).',
          'মাটির আর্দ্রতা ${_f0(moisture)}%, এই ফসলের পছন্দের '
              '${_f0(requirements.moistureMin)}–${_f0(requirements.moistureMax)}%-এর চেয়ে শুষ্ক।',
        ),
      );
    } else if (moisture > requirements.moistureMax) {
      final penalty = (12 + (moisture - requirements.moistureMax) * 0.7)
          .round()
          .clamp(6, 30);
      penalize(
        penalty,
        _text(
          'Soil moisture ${_f0(moisture)}% is wetter than this crop prefers '
              '(${_f0(requirements.moistureMin)}–${_f0(requirements.moistureMax)}%).',
          'মাটির আর্দ্রতা ${_f0(moisture)}%, এই ফসলের পছন্দের '
              '${_f0(requirements.moistureMin)}–${_f0(requirements.moistureMax)}%-এর চেয়ে ভেজা।',
        ),
      );
    } else {
      praise(
        _text(
          'Soil moisture ${_f0(moisture)}% is in the preferred range.',
          'মাটির আর্দ্রতা ${_f0(moisture)}% পছন্দের পরিসরের মধ্যে।',
        ),
      );
    }

    final averageMax = forecast.days.isEmpty
        ? forecast.temperatureC
        : forecast.days.map((day) => day.maxC).reduce((a, b) => a + b) /
              forecast.days.length;
    final temperature = averageMax + overrides.temperatureDeltaC;
    if (temperature < requirements.temperatureMin) {
      final penalty = ((requirements.temperatureMin - temperature) * 6)
          .round()
          .clamp(4, 20);
      penalize(
        penalty,
        _text(
          'The forecast average of ${_f0(temperature)}°C is cooler than the '
              'crop\'s ${_f0(requirements.temperatureMin)}°C minimum.',
          'পূর্বাভাসের গড় ${_f0(temperature)}°C ফসলের সর্বনিম্ন '
              '${_f0(requirements.temperatureMin)}°C-এর চেয়ে ঠান্ডা।',
        ),
      );
    } else if (temperature > requirements.temperatureMax) {
      final penalty = ((temperature - requirements.temperatureMax) * 6)
          .round()
          .clamp(4, 20);
      penalize(
        penalty,
        _text(
          'The forecast average of ${_f0(temperature)}°C is warmer than the '
              'crop\'s ${_f0(requirements.temperatureMax)}°C limit.',
          'পূর্বাভাসের গড় ${_f0(temperature)}°C ফসলের সর্বোচ্চ '
              '${_f0(requirements.temperatureMax)}°C-এর চেয়ে উষ্ণ।',
        ),
      );
    } else {
      praise(
        _text(
          'The ${_f0(temperature)}°C forecast average suits this crop.',
          'পূর্বাভাসের গড় ${_f0(temperature)}°C এই ফসলের জন্য উপযোগী।',
        ),
      );
    }

    final totalRain =
        forecast.days.fold<double>(0, (sum, day) => sum + day.rainfallMm) +
        overrides.rainfallDeltaMm;
    if (totalRain < requirements.rainfallMin) {
      final penalty =
          ((requirements.rainfallMin - totalRain) *
                  0.3 *
                  requirements.droughtSensitivity)
              .round()
              .clamp(0, 18);
      if (penalty >= 4) {
        penalize(
          penalty,
          _text(
            'Only ${_f0(totalRain)} mm of rain is forecast; this crop prefers '
                'at least ${_f0(requirements.rainfallMin)} mm over 7 days.',
            'মাত্র ${_f0(totalRain)} mm বৃষ্টির পূর্বাভাস; এই ফসল ৭ দিনে '
                'অন্তত ${_f0(requirements.rainfallMin)} mm পছন্দ করে।',
          ),
        );
      } else {
        praise(
          _text(
            'Rainfall is close to this crop\'s lower range.',
            'বৃষ্টিপাত এই ফসলের নিম্ন পরিসরের কাছাকাছি।',
          ),
        );
      }
    } else if (totalRain > requirements.rainfallMax) {
      final penalty =
          ((totalRain - requirements.rainfallMax) *
                  0.15 *
                  requirements.floodSensitivity)
              .round()
              .clamp(0, 18);
      if (penalty >= 4) {
        penalize(
          penalty,
          _text(
            '${_f0(totalRain)} mm of rain is above the crop\'s '
                '${_f0(requirements.rainfallMax)} mm upper range and raises '
                'waterlogging risk.',
            '${_f0(totalRain)} mm বৃষ্টি ফসলের সর্বোচ্চ '
                '${_f0(requirements.rainfallMax)} mm সীমার উপরে এবং '
                'জলাবদ্ধতার ঝুঁকি বাড়ায়।',
          ),
        );
      } else {
        praise(
          _text(
            'Rainfall is slightly above the crop\'s upper range.',
            'বৃষ্টিপাত এই ফসলের উপরের পরিসরের সামান্য বেশি।',
          ),
        );
      }
    } else {
      praise(
        _text(
          '7-day rainfall of ${_f0(totalRain)} mm fits the crop\'s '
              '${_f0(requirements.rainfallMin)}–${_f0(requirements.rainfallMax)} mm range.',
          '৭ দিনের বৃষ্টি ${_f0(totalRain)} mm ফসলের '
              '${_f0(requirements.rainfallMin)}–${_f0(requirements.rainfallMax)} mm পরিসরের মধ্যে।',
        ),
      );
    }

    return CropRecommendation(
      crop: crop,
      score: score.clamp(5, 100),
      factors: factors,
    );
  }

  String _f1(double value) => value.toStringAsFixed(1);

  String _f0(double value) => value.toStringAsFixed(0);

  BilingualText _text(String en, String bn) {
    return BilingualText(en, BengaliDigits.convert(bn));
  }
}
