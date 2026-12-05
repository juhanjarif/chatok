import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/data_badge.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../fields/domain/entities/field.dart';
import '../../../fields/presentation/providers/fields_providers.dart';
import '../../../fields/presentation/widgets/field_pill_switcher.dart';
import '../../../soil/domain/entities/soil_reading.dart';
import '../../../soil/domain/entities/soil_status.dart';
import '../../../soil/domain/services/soil_interpreter.dart';
import '../../../soil/presentation/providers/soil_providers.dart';
import '../../../soil/presentation/soil_labels.dart';
import '../../../weather/domain/entities/weather_forecast.dart';
import '../../../weather/presentation/providers/weather_providers.dart';
import '../../domain/entities/crop_recommendation.dart';
import '../providers/advice_providers.dart';
import '../widgets/explanation_sheet.dart';
import '../widgets/recommendation_card.dart';

class AdvicePage extends ConsumerWidget {
  const AdvicePage({super.key});

  void _showExplanation(
    BuildContext context, {
    required Field field,
    required SoilReading reading,
    required WeatherForecast forecast,
    required List<CropRecommendation> recommendations,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (_) => ExplanationSheet(
        field: field,
        reading: reading,
        forecast: forecast,
        recommendations: recommendations,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fieldsAsync = ref.watch(fieldsProvider);
    final fields = fieldsAsync.value ?? const <Field>[];
    final soilAsync = ref.watch(soilReadingsProvider);
    final selectedField = ref.watch(selectedFieldProvider);
    final reading = selectedField == null
        ? null
        : ref.watch(latestSoilReadingProvider(selectedField.id));
    final recommendations = selectedField == null
        ? const <CropRecommendation>[]
        : ref.watch(fieldRecommendationsProvider(selectedField.id));
    final forecast = selectedField == null
        ? null
        : ref.watch(
            weatherForecastProvider((
              fieldId: selectedField.id,
              locationLabel: selectedField.locationLabel,
            )),
          );

    final loading =
        fieldsAsync.isLoading || (selectedField != null && soilAsync.isLoading);

    if (loading) {
      return const Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              color: AppColors.canopy,
            ),
          ),
        ),
      );
    }

    if (fields.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              const _AdviceHeader(field: null),
              const SizedBox(height: 28),
              EmptyState(
                icon: Icons.landscape_outlined,
                title: l10n.noFieldsTitle,
                message: l10n.noFieldsBody,
                action: AppButton(
                  label: l10n.addFirstField,
                  icon: Icons.add_rounded,
                  expand: false,
                  onPressed: () => context.push('/fields/new'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            _AdviceHeader(field: selectedField),
            const SizedBox(height: 14),
            FieldPillSwitcher(
              fields: fields,
              selectedId: selectedField?.id,
              onSelect: (fieldId) =>
                  ref.read(selectedFieldIdProvider.notifier).select(fieldId),
            ),
            const SizedBox(height: 16),
            if (selectedField == null || reading == null)
              EmptyState(
                icon: Icons.science_outlined,
                title: l10n.noReading,
                message: l10n.soilTestSubtitle,
                action: AppButton(
                  label: l10n.testSoil,
                  icon: Icons.science_outlined,
                  expand: false,
                  onPressed: selectedField == null
                      ? null
                      : () => context.push('/fields/${selectedField.id}/soil'),
                ),
              )
            else ...[
              _SoilStrip(reading: reading),
              const SizedBox(height: 16),
              if (recommendations.isNotEmpty) ...[
                _BestMatchCard(
                  recommendation: recommendations.first,
                  onTap: () =>
                      context.push('/advice/${recommendations.first.crop.id}'),
                ),
                const SizedBox(height: 12),
                _ExplainCta(
                  onTap: () => _showExplanation(
                    context,
                    field: selectedField,
                    reading: reading,
                    forecast: forecast!,
                    recommendations: recommendations,
                  ),
                ),
                const SizedBox(height: 20),
                SectionHeader(title: l10n.rankedCrops),
                const SizedBox(height: 10),
                for (var i = 0; i < recommendations.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: RecommendationCard(
                      recommendation: recommendations[i],
                      rank: i + 1,
                      onTap: () =>
                          context.push('/advice/${recommendations[i].crop.id}'),
                    ),
                  ),
                const SizedBox(height: 4),
                InfoBanner(
                  title: l10n.uncertainty,
                  message: l10n.uncertaintyBody,
                  tone: StatusTone.caution,
                  icon: Icons.info_outline_rounded,
                ),
              ] else ...[
                EmptyState(
                  icon: Icons.eco_outlined,
                  title: l10n.noCropsInSeason,
                  message: l10n.whatIfNote,
                  action: AppButton(
                    label: l10n.whatIfTitle,
                    icon: Icons.tune_rounded,
                    variant: AppButtonVariant.secondary,
                    expand: false,
                    onPressed: () => context.push('/whatif'),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _AdviceHeader extends StatelessWidget {
  const _AdviceHeader({required this.field});

  final Field? field;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.adviceTitle,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontSize: 21, letterSpacing: -0.3),
              ),
              const SizedBox(height: 3),
              Text(
                l10n.adviceSubtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (field != null)
          RoundIconButton(
            icon: Icons.science_outlined,
            tooltip: l10n.testSoil,
            onPressed: () => context.push('/fields/${field!.id}/soil'),
          ),
      ],
    );
  }
}

class _SoilStrip extends StatelessWidget {
  const _SoilStrip({required this.reading});

  final SoilReading reading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              DataBadge(simulated: reading.isSimulated),
              const Spacer(),
              const Icon(
                Icons.schedule_rounded,
                size: 11,
                color: AppColors.inkFaint,
              ),
              const SizedBox(width: 4),
              Text(
                AppFormatters.updatedAgo(context, reading.timestamp),
                style: const TextStyle(
                  fontSize: 9.5,
                  color: AppColors.inkMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniSoilMetric(
                  label: l10n.ph,
                  value: AppFormatters.number(context, reading.ph, digits: 1),
                  metric: SoilMetric.ph,
                  reading: reading,
                ),
              ),
              Container(width: 1, height: 32, color: AppColors.lineSoft),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: _MiniSoilMetric(
                    label: '${l10n.ec} (dS/m)',
                    value: AppFormatters.number(
                      context,
                      reading.ecDsPerM,
                      digits: 1,
                    ),
                    metric: SoilMetric.ec,
                    reading: reading,
                  ),
                ),
              ),
              Container(width: 1, height: 32, color: AppColors.lineSoft),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: _MiniSoilMetric(
                    label: l10n.moisture,
                    value: AppFormatters.percent(context, reading.moisturePct),
                    metric: SoilMetric.moisture,
                    reading: reading,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniSoilMetric extends StatelessWidget {
  const _MiniSoilMetric({
    required this.label,
    required this.value,
    required this.metric,
    required this.reading,
  });

  final String label;
  final String value;
  final SoilMetric metric;
  final SoilReading reading;

  @override
  Widget build(BuildContext context) {
    final status = SoilInterpreter.statusFor(reading, metric);
    final tone = soilStatusTone(status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 9, color: AppColors.inkMuted),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(width: 4),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: tone.foreground,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        Text(
          soilMetricStatusLabel(context, metric, status),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 8,
            color: tone.foreground,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _BestMatchCard extends StatelessWidget {
  const _BestMatchCard({required this.recommendation, required this.onTap});

  final CropRecommendation recommendation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final crop = recommendation.crop;
    final strength =
        recommendation.strongestStrength?.message.localized(context) ??
        recommendation.strongestConcern?.message.localized(context) ??
        '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          boxShadow: [
            BoxShadow(
              color: AppColors.canopyDeep.withValues(alpha: 0.25),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          size: 11,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.bestMatch,
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    crop.name.localized(context),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${crop.category.localized(context)} · '
                    '${crop.plantingWindow.localized(context)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 13,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          strength,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            height: 1.35,
                            color: Colors.white.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 74,
              height: 74,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 74,
                    height: 74,
                    child: CircularProgressIndicator(
                      value: recommendation.score / 100,
                      strokeWidth: 5.5,
                      backgroundColor: Colors.white.withValues(alpha: 0.16),
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                      strokeCap: StrokeCap.round,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        AppFormatters.number(context, recommendation.score),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '/ 100',
                        style: TextStyle(
                          fontSize: 8,
                          color: Colors.white.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExplainCta extends StatelessWidget {
  const _ExplainCta({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      border: Border.all(color: AppColors.water.withValues(alpha: 0.18)),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.water, AppColors.canopy],
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              size: 19,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.explainResult,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.aiDisclaimer,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.5,
                    height: 1.35,
                    color: AppColors.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.arrow_forward_rounded,
            size: 18,
            color: AppColors.water,
          ),
        ],
      ),
    );
  }
}
