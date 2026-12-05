import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../fields/presentation/utils/demo_field_labels.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/weather_forecast.dart';
import '../weather_labels.dart';

class WeatherHeroCard extends StatelessWidget {
  const WeatherHeroCard({super.key, required this.forecast, this.onAlertsTap});

  final WeatherForecast forecast;
  final VoidCallback? onAlertsTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maxRain = forecast.days.fold<double>(
      0,
      (value, day) => math.max(value, day.rainfallMm),
    );
    final dryWeek =
        forecast.days.fold<double>(0, (value, day) => value + day.rainfallMm) <
        6;

    final (bannerIcon, bannerText, bannerColor) = maxRain >= 20
        ? (Icons.umbrella_outlined, l10n.heavyRainRisk, AppColors.sunSoft)
        : dryWeek
        ? (Icons.wb_sunny_outlined, l10n.drySpellRisk, AppColors.sunSoft)
        : (Icons.water_drop_outlined, l10n.rainChance, AppColors.waterSoft);

    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.canopyDeep.withValues(alpha: 0.26),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -50,
            right: -30,
            child: _Ring(size: 150, opacity: 0.10),
          ),
          Positioned(
            bottom: -70,
            left: -40,
            child: _Ring(size: 170, opacity: 0.07),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        displayFieldLocation(context, forecast.locationLabel),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.white.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                    Icon(
                      Icons.cloud_outlined,
                      size: 12,
                      color: Colors.white.withValues(alpha: 0.55),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Open-Meteo',
                      style: TextStyle(
                        fontSize: 9.5,
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${AppFormatters.number(context, forecast.temperatureC)}°',
                      style: const TextStyle(
                        fontSize: 44,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -1.5,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(
                            weatherConditionIcon(forecast.condition),
                            size: 16,
                            color: AppColors.sunSoft,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            weatherConditionLabel(context, forecast.condition),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          l10n.humidity,
                          style: TextStyle(
                            fontSize: 9.5,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                        Text(
                          AppFormatters.percent(context, forecast.humidityPct),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.wind,
                          style: TextStyle(
                            fontSize: 9.5,
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                        ),
                        Text(
                          '${AppFormatters.number(context, forecast.windKph)} km/h',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: onAlertsTap,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.10),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(bannerIcon, size: 15, color: bannerColor),
                        const SizedBox(width: 7),
                        Expanded(
                          child: Text(
                            '$bannerText · ${AppFormatters.millimeters(context, maxRain)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 17,
                          color: Colors.white.withValues(alpha: 0.55),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    for (var i = 0; i < forecast.days.length.clamp(0, 5); i++)
                      Expanded(
                        child: _MiniDay(day: forecast.days[i], index: i),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniDay extends StatelessWidget {
  const _MiniDay({required this.day, required this.index});

  final WeatherDay day;
  final int index;

  @override
  Widget build(BuildContext context) {
    final label = index == 0
        ? context.l10n.today
        : AppFormatters.weekday(context, day.date);
    return Column(
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 9,
            color: Colors.white.withValues(alpha: 0.58),
          ),
        ),
        const SizedBox(height: 5),
        Icon(
          weatherConditionIcon(day.condition),
          size: 16,
          color: day.condition == WeatherCondition.clear
              ? AppColors.sunSoft
              : Colors.white.withValues(alpha: 0.9),
        ),
        const SizedBox(height: 4),
        Text(
          '${AppFormatters.number(context, day.maxC)}°',
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white.withValues(alpha: opacity),
          width: 1.2,
        ),
      ),
    );
  }
}
