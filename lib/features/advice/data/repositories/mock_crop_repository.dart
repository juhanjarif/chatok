import '../../../../core/l10n/bilingual_text.dart';
import '../../domain/entities/crop.dart';
import '../../domain/repositories/crop_repository.dart';

/// Illustrative crop table. Every requirement and economic range carries a
/// source reference, as required by the SRS, and can later move to a table
/// without touching the engine.
class MockCropRepository implements CropRepository {
  const MockCropRepository();

  static const requirementsSource =
      'FAO EcoCrop; BARI crop guide (illustrative values)';
  static const economicsSource =
      'Public cost-of-production estimates (illustrative range)';

  @override
  List<Crop> allCrops() => const [
    Crop(
      id: 'crop-rice',
      name: BilingualText('Rice (Boro)', 'ধান (বোরো)'),
      category: BilingualText('Cereal', 'দানাশস্য'),
      season: CropSeason.rabi,
      plantingWindow: BilingualText('Dec – Jan', 'ডিসেম্বর – জানুয়ারি'),
      plantingMonths: {12, 1},
      durationDays: 140,
      requirements: CropRequirements(
        phMin: 5.5,
        phMax: 7.0,
        ecMax: 2.0,
        moistureMin: 35,
        moistureMax: 60,
        temperatureMin: 20,
        temperatureMax: 35,
        rainfallMin: 30,
        rainfallMax: 150,
        droughtSensitivity: 0.95,
        floodSensitivity: 0.9,
        sourceRef: requirementsSource,
      ),
      varieties: [
        CropVariety(
          name: BilingualText('BRRI dhan67', 'ব্রি ধান৬৭'),
          trait: BilingualText(
            'Salt tolerant, moderate yield',
            'লবণ-সহনশীল, মাঝারি ফলন',
          ),
        ),
        CropVariety(
          name: BilingualText('BRRI dhan28', 'ব্রি ধান২৮'),
          trait: BilingualText(
            'Short duration, high yield',
            'স্বল্পমেয়াদি, উচ্চ ফলন',
          ),
        ),
      ],
      economics: CropEconomics(
        costPerDecimal: MoneyRange(low: 2800, likely: 3200, high: 3700),
        incomePerDecimal: MoneyRange(low: 5200, likely: 6400, high: 7600),
        sourceRef: economicsSource,
      ),
    ),
    Crop(
      id: 'crop-mustard',
      name: BilingualText('Mustard', 'সরিষা'),
      category: BilingualText('Oilseed', 'তেলজাতীয় ফসল'),
      season: CropSeason.rabi,
      plantingWindow: BilingualText('Nov – Dec', 'নভেম্বর – ডিসেম্বর'),
      plantingMonths: {11, 12},
      durationDays: 85,
      requirements: CropRequirements(
        phMin: 6.0,
        phMax: 7.5,
        ecMax: 3.5,
        moistureMin: 18,
        moistureMax: 35,
        temperatureMin: 10,
        temperatureMax: 26,
        rainfallMin: 5,
        rainfallMax: 60,
        droughtSensitivity: 0.55,
        floodSensitivity: 0.45,
        sourceRef: requirementsSource,
      ),
      varieties: [
        CropVariety(
          name: BilingualText('BARI Sarisha-14', 'বারি সরিষা-১৪'),
          trait: BilingualText(
            'Short duration, 80 days',
            'স্বল্পমেয়াদি, ৮০ দিন',
          ),
        ),
        CropVariety(
          name: BilingualText('BARI Sarisha-18', 'বারি সরিষা-১৮'),
          trait: BilingualText('Salt tolerant', 'লবণ-সহনশীল'),
        ),
      ],
      economics: CropEconomics(
        costPerDecimal: MoneyRange(low: 1100, likely: 1350, high: 1650),
        incomePerDecimal: MoneyRange(low: 3200, likely: 4200, high: 5200),
        sourceRef: economicsSource,
      ),
    ),
    Crop(
      id: 'crop-lentil',
      name: BilingualText('Lentil', 'মসুর ডাল'),
      category: BilingualText('Pulse', 'ডালজাতীয় ফসল'),
      season: CropSeason.rabi,
      plantingWindow: BilingualText('Nov – Dec', 'নভেম্বর – ডিসেম্বর'),
      plantingMonths: {11, 12},
      durationDays: 100,
      requirements: CropRequirements(
        phMin: 6.0,
        phMax: 7.5,
        ecMax: 2.5,
        moistureMin: 18,
        moistureMax: 35,
        temperatureMin: 15,
        temperatureMax: 28,
        rainfallMin: 5,
        rainfallMax: 50,
        droughtSensitivity: 0.6,
        floodSensitivity: 0.55,
        sourceRef: requirementsSource,
      ),
      varieties: [
        CropVariety(
          name: BilingualText('BARI Masur-6', 'বারি মসুর-৬'),
          trait: BilingualText('Early maturing', 'আগাম পরিপক্ব'),
        ),
        CropVariety(
          name: BilingualText('BARI Masur-8', 'বারি মসুর-৮'),
          trait: BilingualText('Salt tolerant', 'লবণ-সহনশীল'),
        ),
      ],
      economics: CropEconomics(
        costPerDecimal: MoneyRange(low: 1000, likely: 1250, high: 1500),
        incomePerDecimal: MoneyRange(low: 3000, likely: 3800, high: 4700),
        sourceRef: economicsSource,
      ),
    ),
    Crop(
      id: 'crop-potato',
      name: BilingualText('Potato', 'আলু'),
      category: BilingualText('Tuber', 'কন্দাল ফসল'),
      season: CropSeason.rabi,
      plantingWindow: BilingualText('Nov – Dec', 'নভেম্বর – ডিসেম্বর'),
      plantingMonths: {11, 12},
      durationDays: 90,
      requirements: CropRequirements(
        phMin: 5.2,
        phMax: 6.5,
        ecMax: 2.0,
        moistureMin: 22,
        moistureMax: 40,
        temperatureMin: 15,
        temperatureMax: 25,
        rainfallMin: 10,
        rainfallMax: 60,
        droughtSensitivity: 0.65,
        floodSensitivity: 0.7,
        sourceRef: requirementsSource,
      ),
      varieties: [
        CropVariety(
          name: BilingualText('BARI Alu-7', 'বারি আলু-৭'),
          trait: BilingualText('Early, 85 days', 'আগাম, ৮৫ দিন'),
        ),
        CropVariety(
          name: BilingualText('BARI Alu-72', 'বারি আলু-৭২'),
          trait: BilingualText('Heat tolerant', 'তাপ-সহনশীল'),
        ),
      ],
      economics: CropEconomics(
        costPerDecimal: MoneyRange(low: 3200, likely: 3800, high: 4600),
        incomePerDecimal: MoneyRange(low: 7500, likely: 9300, high: 11500),
        sourceRef: economicsSource,
      ),
    ),
    Crop(
      id: 'crop-wheat',
      name: BilingualText('Wheat', 'গম'),
      category: BilingualText('Cereal', 'দানাশস্য'),
      season: CropSeason.rabi,
      plantingWindow: BilingualText('Nov – Dec', 'নভেম্বর – ডিসেম্বর'),
      plantingMonths: {11, 12},
      durationDays: 110,
      requirements: CropRequirements(
        phMin: 6.0,
        phMax: 7.5,
        ecMax: 4.0,
        moistureMin: 18,
        moistureMax: 35,
        temperatureMin: 12,
        temperatureMax: 25,
        rainfallMin: 5,
        rainfallMax: 55,
        droughtSensitivity: 0.55,
        floodSensitivity: 0.4,
        sourceRef: requirementsSource,
      ),
      varieties: [
        CropVariety(
          name: BilingualText('BARI Gom-33', 'বারি গম-৩৩'),
          trait: BilingualText('Heat tolerant', 'তাপ-সহনশীল'),
        ),
        CropVariety(
          name: BilingualText('BARI Gom-25', 'বারি গম-২৫'),
          trait: BilingualText('Early maturing', 'আগাম পরিপক্ব'),
        ),
      ],
      economics: CropEconomics(
        costPerDecimal: MoneyRange(low: 1600, likely: 1950, high: 2350),
        incomePerDecimal: MoneyRange(low: 3400, likely: 4300, high: 5200),
        sourceRef: economicsSource,
      ),
    ),
    Crop(
      id: 'crop-sunflower',
      name: BilingualText('Sunflower', 'সূর্যমুখী'),
      category: BilingualText('Oilseed', 'তেলজাতীয় ফসল'),
      season: CropSeason.rabi,
      plantingWindow: BilingualText('Nov – Dec', 'নভেম্বর – ডিসেম্বর'),
      plantingMonths: {11, 12},
      durationDays: 100,
      requirements: CropRequirements(
        phMin: 6.0,
        phMax: 8.0,
        ecMax: 4.5,
        moistureMin: 18,
        moistureMax: 38,
        temperatureMin: 18,
        temperatureMax: 30,
        rainfallMin: 5,
        rainfallMax: 50,
        droughtSensitivity: 0.35,
        floodSensitivity: 0.4,
        sourceRef: requirementsSource,
      ),
      varieties: [
        CropVariety(
          name: BilingualText('BARI Surjomukhi-2', 'বারি সূর্যমুখী-২'),
          trait: BilingualText('Salt tolerant', 'লবণ-সহনশীল'),
        ),
        CropVariety(
          name: BilingualText('Hysun-33', 'হাইসান-৩৩'),
          trait: BilingualText('High oil yield', 'উচ্চ তেল ফলন'),
        ),
      ],
      economics: CropEconomics(
        costPerDecimal: MoneyRange(low: 1200, likely: 1500, high: 1850),
        incomePerDecimal: MoneyRange(low: 3600, likely: 4600, high: 5700),
        sourceRef: economicsSource,
      ),
    ),
    Crop(
      id: 'crop-maize',
      name: BilingualText('Maize', 'ভুট্টা'),
      category: BilingualText('Cereal', 'দানাশস্য'),
      season: CropSeason.rabi,
      plantingWindow: BilingualText('Dec – Jan', 'ডিসেম্বর – জানুয়ারি'),
      plantingMonths: {12, 1},
      durationDays: 110,
      requirements: CropRequirements(
        phMin: 5.8,
        phMax: 7.5,
        ecMax: 2.5,
        moistureMin: 22,
        moistureMax: 45,
        temperatureMin: 18,
        temperatureMax: 32,
        rainfallMin: 15,
        rainfallMax: 80,
        droughtSensitivity: 0.55,
        floodSensitivity: 0.5,
        sourceRef: requirementsSource,
      ),
      varieties: [
        CropVariety(
          name: BilingualText('BARI Hybrid Bhutta-9', 'বারি হাইব্রিড ভুট্টা-৯'),
          trait: BilingualText('High yield', 'উচ্চ ফলন'),
        ),
        CropVariety(
          name: BilingualText('NK-40', 'এনকে-৪০'),
          trait: BilingualText('Drought tolerant', 'খরা-সহনশীল'),
        ),
      ],
      economics: CropEconomics(
        costPerDecimal: MoneyRange(low: 1500, likely: 1800, high: 2200),
        incomePerDecimal: MoneyRange(low: 3700, likely: 4500, high: 5400),
        sourceRef: economicsSource,
      ),
    ),
    Crop(
      id: 'crop-tomato',
      name: BilingualText('Tomato', 'টমেটো'),
      category: BilingualText('Vegetable', 'শাকসবজি'),
      season: CropSeason.rabi,
      plantingWindow: BilingualText('Oct – Dec', 'অক্টো – ডিসেম্বর'),
      plantingMonths: {10, 11, 12},
      durationDays: 110,
      requirements: CropRequirements(
        phMin: 6.0,
        phMax: 7.0,
        ecMax: 2.5,
        moistureMin: 25,
        moistureMax: 45,
        temperatureMin: 18,
        temperatureMax: 30,
        rainfallMin: 10,
        rainfallMax: 60,
        droughtSensitivity: 0.65,
        floodSensitivity: 0.7,
        sourceRef: requirementsSource,
      ),
      varieties: [
        CropVariety(
          name: BilingualText('BARI Tomato-14', 'বারি টমেটো-১৪'),
          trait: BilingualText('Heat tolerant', 'তাপ-সহনশীল'),
        ),
        CropVariety(
          name: BilingualText('BARI Tomato-20', 'বারি টমেটো-২০'),
          trait: BilingualText('High yield', 'উচ্চ ফলন'),
        ),
      ],
      economics: CropEconomics(
        costPerDecimal: MoneyRange(low: 2800, likely: 3500, high: 4300),
        incomePerDecimal: MoneyRange(low: 7800, likely: 9800, high: 12500),
        sourceRef: economicsSource,
      ),
    ),
    Crop(
      id: 'crop-mung',
      name: BilingualText('Mung bean', 'মুগ ডাল'),
      category: BilingualText('Pulse', 'ডালজাতীয় ফসল'),
      season: CropSeason.kharif,
      plantingWindow: BilingualText('Feb – Mar', 'ফেব্রুয়ারি – মার্চ'),
      plantingMonths: {2, 3},
      durationDays: 65,
      requirements: CropRequirements(
        phMin: 6.0,
        phMax: 7.5,
        ecMax: 2.0,
        moistureMin: 20,
        moistureMax: 40,
        temperatureMin: 25,
        temperatureMax: 35,
        rainfallMin: 10,
        rainfallMax: 70,
        droughtSensitivity: 0.5,
        floodSensitivity: 0.55,
        sourceRef: requirementsSource,
      ),
      varieties: [
        CropVariety(
          name: BilingualText('BARI Mug-6', 'বারি মুগ-৬'),
          trait: BilingualText(
            'Short duration, 60 days',
            'স্বল্পমেয়াদি, ৬০ দিন',
          ),
        ),
        CropVariety(
          name: BilingualText('BARI Mug-8', 'বারি মুগ-৮'),
          trait: BilingualText('Salt tolerant', 'লবণ-সহনশীল'),
        ),
      ],
      economics: CropEconomics(
        costPerDecimal: MoneyRange(low: 800, likely: 1000, high: 1250),
        incomePerDecimal: MoneyRange(low: 2500, likely: 3200, high: 4000),
        sourceRef: economicsSource,
      ),
    ),
    Crop(
      id: 'crop-sesame',
      name: BilingualText('Sesame', 'তিল'),
      category: BilingualText('Oilseed', 'তেলজাতীয় ফসল'),
      season: CropSeason.kharif,
      plantingWindow: BilingualText('Feb – Mar', 'ফেব্রুয়ারি – মার্চ'),
      plantingMonths: {2, 3},
      durationDays: 80,
      requirements: CropRequirements(
        phMin: 6.0,
        phMax: 8.0,
        ecMax: 2.5,
        moistureMin: 18,
        moistureMax: 35,
        temperatureMin: 25,
        temperatureMax: 35,
        rainfallMin: 5,
        rainfallMax: 50,
        droughtSensitivity: 0.35,
        floodSensitivity: 0.5,
        sourceRef: requirementsSource,
      ),
      varieties: [
        CropVariety(
          name: BilingualText('BARI Til-4', 'বারি তিল-৪'),
          trait: BilingualText('Short duration', 'স্বল্পমেয়াদি'),
        ),
        CropVariety(
          name: BilingualText('BARI Til-3', 'বারি তিল-৩'),
          trait: BilingualText('Drought tolerant', 'খরা-সহনশীল'),
        ),
      ],
      economics: CropEconomics(
        costPerDecimal: MoneyRange(low: 750, likely: 950, high: 1200),
        incomePerDecimal: MoneyRange(low: 2400, likely: 3100, high: 3900),
        sourceRef: economicsSource,
      ),
    ),
  ];
}
