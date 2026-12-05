import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../fields/presentation/utils/demo_field_labels.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../fields/domain/entities/field.dart';
import '../../../fields/presentation/providers/fields_providers.dart';
import '../../domain/entities/climate_alert.dart';
import '../alert_labels.dart';
import '../providers/alerts_providers.dart';

class AlertsPage extends ConsumerWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final fieldsAsync = ref.watch(fieldsProvider);
    final alerts = ref.watch(activeAlertsProvider);
    final fieldCount = alerts.map((alert) => alert.fieldId).toSet().length;

    if (fieldsAsync.isLoading) {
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

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.alertsTitle,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontSize: 21, letterSpacing: -0.3),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        l10n.alertsSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                RoundIconButton(
                  icon: Icons.refresh_rounded,
                  tooltip: l10n.retry,
                  onPressed: () => ref.invalidate(fieldsProvider),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _AlertSummary(count: alerts.length, fieldCount: fieldCount),
            const SizedBox(height: 18),
            if (alerts.isEmpty)
              EmptyState(
                icon: Icons.verified_outlined,
                title: l10n.noAlertsTitle,
                message: l10n.noAlertsBody,
              )
            else ...[
              SectionHeader(title: l10n.activeAlerts),
              const SizedBox(height: 10),
              for (final alert in alerts)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _AlertCard(
                    alert: alert,
                    field: ref.watch(fieldByIdProvider(alert.fieldId)),
                    onTap: () => context.push('/fields/${alert.fieldId}'),
                  ),
                ),
              const SizedBox(height: 4),
              InfoBanner(
                message: l10n.alertSourceNote,
                tone: StatusTone.info,
                icon: Icons.verified_outlined,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AlertSummary extends StatelessWidget {
  const _AlertSummary({required this.count, required this.fieldCount});

  final int count;
  final int fieldCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hasAlerts = count > 0;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: hasAlerts
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF7C2D12), Color(0xFFB45309)],
              )
            : AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: (hasAlerts ? AppColors.warning : AppColors.canopyDeep)
                .withValues(alpha: 0.24),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              hasAlerts ? Icons.warning_amber_rounded : Icons.verified_outlined,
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
                  l10n.alertsTitle,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  l10n.alertsAcrossFields(count, fieldCount),
                  style: TextStyle(
                    fontSize: 10.5,
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
              ],
            ),
          ),
          Text(
            AppFormatters.number(context, count),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              height: 1,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.alert,
    required this.field,
    required this.onTap,
  });

  final ClimateAlert alert;
  final Field? field;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tone = alertSeverityTone(alert.severity);
    final typeColor = alertTypeColor(alert.type);
    final actions = alertActions(context, alert.type);

    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: onTap,
      border: Border.all(color: tone.foreground.withValues(alpha: 0.18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: tone.background,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  alertTypeIcon(alert.type),
                  size: 20,
                  color: typeColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            alertTypeLabel(context, alert.type),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 6),
                        StatusChip(
                          label: alertSeverityLabel(context, alert.severity),
                          tone: tone,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 11,
                          color: AppColors.inkFaint,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            '${field?.displayName(context) ?? l10n.fieldDetails} · '
                            '${alertWindow(context, alert)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 9.5,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            alertDescription(context, alert),
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: AppColors.lineSoft),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.recommendedActions,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkMuted,
                  ),
                ),
                const SizedBox(height: 5),
                for (final action in actions)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 13,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            action,
                            style: const TextStyle(
                              fontSize: 10.5,
                              height: 1.4,
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
