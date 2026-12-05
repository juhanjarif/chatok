import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../utils/demo_field_labels.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../soil/domain/services/soil_interpreter.dart';
import '../../../soil/presentation/providers/soil_providers.dart';
import '../../../soil/presentation/soil_labels.dart';
import '../../domain/entities/field.dart';
import '../utils/field_labels.dart';
import 'field_map_canvas.dart';

class FieldCard extends ConsumerWidget {
  const FieldCard({super.key, required this.field, required this.onTap});

  final Field field;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final reading = ref.watch(latestSoilReadingProvider(field.id));
    final overall = reading == null ? null : SoilInterpreter.overall(reading);
    return AppCard(
      padding: const EdgeInsets.all(10),
      onTap: onTap,
      boxShadow: [
        BoxShadow(
          color: AppColors.ink.withValues(alpha: 0.04),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 80,
              height: 80,
              child: FieldMapCanvas(
                points: field.boundary,
                center: field.centroid,
                borderRadius: 14,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        field.displayName(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 19,
                      color: AppColors.inkFaint,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: AppColors.inkFaint,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        '${displayFieldLocation(context, field.locationLabel)} · ${AppFormatters.areaPrimary(context, field.areaHectares)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    StatusChip(
                      label: waterSourceLabel(context, field.waterSource),
                      icon: waterSourceIcon(field.waterSource),
                      tone: StatusTone.water,
                      dense: true,
                    ),
                    const SizedBox(width: 6),
                    StatusChip(
                      label: overall == null
                          ? l10n.noReading
                          : soilStatusLabel(context, overall),
                      icon: Icons.science_outlined,
                      tone: overall == null
                          ? StatusTone.neutral
                          : soilStatusTone(overall),
                      dense: true,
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
