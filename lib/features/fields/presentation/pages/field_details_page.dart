import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../utils/demo_field_labels.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../weather/presentation/providers/weather_providers.dart';
import '../../../weather/presentation/widgets/forecast_card.dart';
import '../../../soil/presentation/providers/soil_providers.dart';
import '../../../soil/presentation/widgets/reading_summary_card.dart';
import '../../domain/entities/field.dart';
import '../providers/fields_providers.dart';
import '../utils/field_labels.dart';
import '../widgets/field_map_canvas.dart';
import '../widgets/map_chip.dart';

class FieldDetailsPage extends ConsumerWidget {
  const FieldDetailsPage({super.key, required this.fieldId});

  final String fieldId;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/fields');
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Field field,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.deleteFieldQuestion),
          content: Text(l10n.deleteFieldBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.delete),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    await ref.read(fieldsProvider.notifier).deleteField(field.id);
    if (!context.mounted) return;
    context.go('/fields');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fieldsAsync = ref.watch(fieldsProvider);
    final field = ref.watch(fieldByIdProvider(fieldId));

    if (field == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                RoundIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: l10n.back,
                  onPressed: () => _back(context),
                ),
                if (fieldsAsync.isLoading)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        color: AppColors.canopy,
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: Center(
                      child: EmptyState(
                        icon: Icons.wrong_location_outlined,
                        title: l10n.fieldNotFound,
                        message: l10n.fieldNotFoundBody,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    final forecast = ref.watch(
      weatherForecastProvider((
        fieldId: field.id,
        locationLabel: field.locationLabel,
      )),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: l10n.back,
                    onPressed: () => _back(context),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.fieldDetails,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  RoundIconButton(
                    icon: Icons.edit_outlined,
                    tooltip: l10n.editField,
                    onPressed: () => context.push('/fields/${field.id}/edit'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                children: [
                  _MapBanner(field: field),
                  const SizedBox(height: 16),
                  Text(
                    field.displayName(context),
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 13,
                        color: AppColors.inkMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${displayFieldLocation(context, field.locationLabel)} · ${AppFormatters.areaPrimary(context, field.areaHectares)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _SummaryCard(field: field),
                  const SizedBox(height: 20),
                  SectionHeader(
                    title: l10n.soilHealth,
                    subtitle: l10n.lastReading,
                  ),
                  const SizedBox(height: 8),
                  _SoilCard(field: field),
                  const SizedBox(height: 20),
                  ForecastCard(forecast: forecast),
                  const SizedBox(height: 20),
                  _AdvicePromo(
                    onTap: () {
                      ref
                          .read(selectedFieldIdProvider.notifier)
                          .select(field.id);
                      context.go('/advice');
                    },
                  ),
                  const SizedBox(height: 22),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: () => _confirmDelete(context, ref, field),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.danger,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 8,
                        ),
                        textStyle: const TextStyle(
                          fontFamily: 'HindSiliguri',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline_rounded, size: 17),
                      label: Text(l10n.deleteField),
                    ),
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

class _MapBanner extends StatelessWidget {
  const _MapBanner({required this.field});

  final Field field;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Container(
      height: 220,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.08),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: FieldMapCanvas(
              points: field.boundary,
              center: field.centroid,
              borderRadius: 0,
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            child: MapChip(
              icon: Icons.map_outlined,
              label: l10n.mapIllustration,
            ),
          ),
          Positioned(
            bottom: 12,
            right: 12,
            child: MapChip(
              icon: Icons.square_foot_rounded,
              label: AppFormatters.areaPrimary(context, field.areaHectares),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.field});

  final Field field;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  icon: Icons.square_foot_rounded,
                  label: l10n.area,
                  value: AppFormatters.areaPrimary(context, field.areaHectares),
                ),
              ),
              Container(width: 1, height: 42, color: AppColors.lineSoft),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 14),
                  child: _SummaryItem(
                    icon: waterSourceIcon(field.waterSource),
                    label: l10n.waterSource,
                    value: waterSourceLabel(context, field.waterSource),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.straighten_rounded,
                size: 13,
                color: AppColors.inkFaint,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  AppFormatters.areaTriplet(context, field.areaHectares),
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.inkMuted,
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

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: AppColors.canopy),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 9.5,
                  color: AppColors.inkMuted,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SoilCard extends ConsumerWidget {
  const _SoilCard({required this.field});

  final Field field;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reading = ref.watch(latestSoilReadingProvider(field.id));

    if (reading != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ReadingSummaryCard(reading: reading),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => context.push('/fields/${field.id}/soil'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.canopy,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                textStyle: const TextStyle(
                  fontFamily: 'HindSiliguri',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              icon: const Icon(Icons.science_outlined, size: 15),
              label: Text(l10n.testSoil),
            ),
          ),
        ],
      );
    }

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.canopySoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.science_outlined,
              size: 20,
              color: AppColors.canopy,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.noReading,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.soilTestSubtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => context.push('/fields/${field.id}/soil'),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.canopy,
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              textStyle: const TextStyle(
                fontFamily: 'HindSiliguri',
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 15),
            label: Text(l10n.testSoil),
          ),
        ],
      ),
    );
  }
}

class _AdvicePromo extends StatelessWidget {
  const _AdvicePromo({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      gradient: AppColors.canopyGradient,
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.eco_outlined,
              size: 22,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.viewAdvice,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.adviceSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            Icons.arrow_forward_rounded,
            size: 19,
            color: Colors.white.withValues(alpha: 0.9),
          ),
        ],
      ),
    );
  }
}
