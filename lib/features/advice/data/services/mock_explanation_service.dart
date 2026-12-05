import '../../../../core/utils/bengali_digits.dart';
import '../../../soil/domain/entities/soil_reading.dart';
import '../../../weather/domain/entities/weather_forecast.dart';
import '../../domain/entities/crop_recommendation.dart';
import '../../domain/services/explanation_service.dart';

/// Restates the figures and reasons produced by the suitability engine.
class MockExplanationService implements ExplanationService {
  const MockExplanationService();

  @override
  Future<String> explain({
    required String fieldName,
    required SoilReading reading,
    required WeatherForecast forecast,
    required List<CropRecommendation> recommendations,
    required String languageCode,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 1300));
    final bangla = languageCode == 'bn';
    String digits(String value) =>
        bangla ? BengaliDigits.convert(value) : value;

    if (recommendations.isEmpty) {
      return bangla
          ? '$fieldName জমির জন্য এই মৌসুমে উপযোগী ফসল পাওয়া যায়নি। মাটি পরীক্ষা করুন বা পরিস্থিতি পরীক্ষায় বৃষ্টি, তাপমাত্রা ও লবণাক্ততা বদলে দেখুন। এটি ফলনের নিশ্চয়তা নয়।'
          : 'No crop currently fits the planting window for $fieldName. Take a soil reading or use Scenario test to compare rainfall, temperature and salinity. This is not a yield guarantee.';
    }

    final ph = digits(reading.ph.toStringAsFixed(1));
    final ec = digits(reading.ecDsPerM.toStringAsFixed(1));
    final moisture = digits(reading.moisturePct.toStringAsFixed(0));
    final totalRain = digits(
      forecast.days
          .fold<double>(0, (sum, day) => sum + day.rainfallMm)
          .toStringAsFixed(0),
    );
    final averageMax = forecast.days.isEmpty
        ? forecast.temperatureC
        : forecast.days.map((day) => day.maxC).reduce((a, b) => a + b) /
              forecast.days.length;
    final temperature = digits(averageMax.toStringAsFixed(0));

    final top = recommendations.first;
    final second = recommendations.length > 1 ? recommendations[1] : null;
    final strength = top.strongestStrength?.message.forLanguage(languageCode);
    final caution = top.strongestConcern?.message.forLanguage(languageCode);

    final topScore = digits(top.score.toString());
    final paragraphs = <String>[
      if (bangla) ...[
        '$fieldName জমির সর্বশেষ মাটি পরীক্ষায় pH $ph, লবণাক্ততা $ec dS/m এবং আর্দ্রতা $moisture% পাওয়া গেছে। '
            'আগামী ৭ দিনে প্রায় $totalRain mm বৃষ্টি হতে পারে। গড় সর্বোচ্চ তাপমাত্রা প্রায় $temperature°C থাকতে পারে।',
        'এই তথ্য অনুযায়ী ${top.crop.name.bn} সবচেয়ে উপযোগী ($topScore/১০০)।'
            '${strength == null ? '' : ' $strength'}',
        if (caution != null) 'যে বিষয়টি খেয়াল রাখবেন: $caution',
        if (second != null)
          'এর পরের উপযোগী ফসল ${second.crop.name.bn} (${digits(second.score.toString())}/১০০)। '
              'এর বপনের সময় ${second.crop.plantingWindow.bn}।',
        'এই ব্যাখ্যাটি একই নিয়মভিত্তিক হিসাব সহজ ভাষায় দেখায়। এটি ফলন বা লাভের নিশ্চয়তা নয়।',
      ] else ...[
        'The latest soil reading for $fieldName shows pH $ph, salinity of $ec dS/m and $moisture% moisture. '
            'Around $totalRain mm of rain is expected over the next 7 days, with an average high of about $temperature°C.',
        'Based on these conditions, ${top.crop.name.en} is the most suitable option ($topScore/100).'
            '${strength == null ? '' : ' $strength'}',
        if (caution != null) 'Watch out for: $caution',
        if (second != null)
          'The next best option is ${second.crop.name.en} (${second.score}/100). '
              'Its planting window is ${second.crop.plantingWindow.en}.',
        'This explanation summarizes the same rule-based calculation used for the ranking. It does not guarantee yield or profit.',
      ],
    ];
    return paragraphs.join('\n\n');
  }
}
