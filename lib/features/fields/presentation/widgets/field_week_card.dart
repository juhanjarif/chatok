import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../advice/domain/entities/crop_recommendation.dart';
import '../../../advice/presentation/advice_labels.dart';
import '../../../advice/presentation/providers/advice_providers.dart';
import '../../../alerts/presentation/alert_labels.dart';
import '../../../alerts/presentation/providers/alerts_providers.dart';
import '../../../soil/presentation/providers/soil_providers.dart';
import '../../domain/entities/field.dart';
import '../providers/fields_providers.dart';
import '../utils/demo_field_labels.dart';
import 'field_pill_switcher.dart';

class FieldWeekCard extends ConsumerWidget {
  const FieldWeekCard({super.key, required this.field, required this.fields});

  final Field field;
  final List<Field> fields;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final alert = ref.watch(alertsForFieldProvider(field.id)).firstOrNull;
    final reading = ref.watch(latestSoilReadingProvider(field.id));
    final loadingReading = ref.watch(
      soilReadingsProvider.select((readings) => readings.isLoading),
    );
    final crop = reading == null
        ? null
        : ref.watch(fieldRecommendationsProvider(field.id)).firstOrNull;

    return AppCard(
      padding: const EdgeInsets.all(15),
      border: Border.all(color: AppColors.line),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_outlined,
                color: AppColors.canopy,
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  l10n.fieldWeekTitle,
                  style: theme.textTheme.titleMedium,
                  semanticsLabel: l10n.fieldWeekTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (fields.length > 1)
            FieldPillSwitcher(
              fields: fields,
              selectedId: field.id,
              onSelect: ref.read(selectedFieldIdProvider.notifier).select,
            )
          else
            Text(field.displayName(context), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          _WeekRow(
            icon: alert == null
                ? Icons.cloud_outlined
                : alertTypeIcon(alert.type),
            label: l10n.fieldWeekWatch,
            detail: alert == null
                ? l10n.explainNoAlerts
                : '${alertTypeLabel(context, alert.type)} · '
                      '${alertWindow(context, alert)}',
          ),
          const SizedBox(height: 9),
          _WeekRow(
            icon: Icons.check_circle_outline_rounded,
            label: l10n.fieldWeekAction,
            detail: alert == null
                ? l10n.fieldWeekNoAlertAction
                : alertActions(context, alert.type).first,
          ),
          const SizedBox(height: 9),
          _WeekRow(
            icon: Icons.eco_outlined,
            label: l10n.fieldWeekCrop,
            detail: _cropSummary(
              context,
              crop,
              needsReading: reading == null,
              loading: loadingReading,
            ),
          ),
          if (reading != null || !loadingReading)
            TextButton.icon(
              onPressed: reading == null
                  ? () => context.push('/fields/${field.id}/soil')
                  : () => context.go('/advice'),
              icon: Icon(
                reading == null
                    ? Icons.science_outlined
                    : Icons.arrow_forward_rounded,
                size: 16,
              ),
              label: Text(
                reading == null ? l10n.testSoil : l10n.fieldWeekViewAdvice,
              ),
            )
          else
            const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 9),
          Text(
            reading?.isSimulated == true
                ? l10n.explainDemoWeatherSoil
                : l10n.explainDemoForecast,
            style: theme.textTheme.bodySmall?.copyWith(
              color: AppColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }

  String _cropSummary(
    BuildContext context,
    CropRecommendation? result, {
    required bool needsReading,
    required bool loading,
  }) {
    final l10n = context.l10n;
    if (needsReading) {
      return loading
          ? l10n.fieldWeekReadingLoading
          : l10n.fieldWeekReadingNeeded;
    }
    if (result == null) return l10n.fieldWeekNoCrop;

    final name = result.crop.name.localized(context);
    final risky = result.band == RecommendationBand.risky;
    final reason = risky ? result.strongestConcern : result.strongestStrength;
    final summary = risky
        ? l10n.fieldWeekRiskyCrop(name)
        : '$name · ${recommendationBandLabel(context, result.band)}';
    return [
      summary,
      if (reason != null) reason.message.localized(context),
    ].join('\n');
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({
    required this.icon,
    required this.label,
    required this.detail,
  });

  final IconData icon;
  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 17, color: AppColors.canopy),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.titleSmall),
              Text(detail, style: text.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}
