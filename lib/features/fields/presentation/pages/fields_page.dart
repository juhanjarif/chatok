import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/fade_slide_in.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../weather/presentation/providers/weather_providers.dart';
import '../../../weather/presentation/widgets/weather_hero_card.dart';
import '../providers/fields_providers.dart';
import '../widgets/field_card.dart';
import '../widgets/field_week_card.dart';

class FieldsPage extends ConsumerWidget {
  const FieldsPage({super.key});

  String _initials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'C';
    final parts = trimmed
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty);
    return parts
        .take(2)
        .map((part) => part.substring(0, 1))
        .join()
        .toUpperCase();
  }

  void _addField(BuildContext context) {
    context.push('/fields/new');
  }

  void _openField(BuildContext context, WidgetRef ref, String fieldId) {
    ref.read(selectedFieldIdProvider.notifier).select(fieldId);
    context.push('/fields/$fieldId');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final user = ref.watch(sessionProvider).user;
    final displayName = user?.displayName(l10n.guestUser) ?? l10n.guestUser;
    final fieldsAsync = ref.watch(fieldsProvider);
    final activeField = ref.watch(selectedFieldProvider);

    final forecast = activeField == null
        ? null
        : ref.watch(
            weatherForecastProvider((
              fieldId: activeField.id,
              locationLabel: activeField.locationLabel,
            )),
          );

    final fieldWidgets = fieldsAsync.when<List<Widget>>(
      data: (fields) {
        if (fields.isEmpty) {
          return [
            EmptyState(
              icon: Icons.landscape_outlined,
              title: l10n.noFieldsTitle,
              message: l10n.noFieldsBody,
              action: AppButton(
                label: l10n.addFirstField,
                icon: Icons.add_rounded,
                expand: false,
                onPressed: () => _addField(context),
              ),
            ),
          ];
        }
        return [
          for (final field in fields)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FieldCard(
                field: field,
                onTap: () => _openField(context, ref, field.id),
              ),
            ),
        ];
      },
      loading: () => const [_FieldsLoading()],
      error: (error, stackTrace) => [
        EmptyState(
          icon: Icons.cloud_off_outlined,
          title: l10n.myFields,
          message: l10n.fieldsLoadError,
          action: AppButton(
            label: l10n.retry,
            icon: Icons.refresh_rounded,
            expand: false,
            onPressed: () => ref.invalidate(fieldsProvider),
          ),
        ),
      ],
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.canopy,
          onRefresh: () async {
            ref.invalidate(fieldsProvider);
            await ref.read(fieldsProvider.future);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.greeting(displayName),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontSize: 21, letterSpacing: -0.3),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          l10n.homeSubtitle,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      RoundIconButton(
                        icon: Icons.notifications_none_rounded,
                        tooltip: l10n.alertsTitle,
                        onPressed: () => context.go('/alerts'),
                      ),
                      Positioned(
                        top: 9,
                        right: 9,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.4),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.canopySoft,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: AppColors.canopy.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Text(
                      _initials(displayName),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.canopy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (activeField != null) ...[
                FieldWeekCard(
                  field: activeField,
                  fields: fieldsAsync.value ?? const [],
                ),
                const SizedBox(height: 18),
              ],
              if (forecast != null) ...[
                FadeSlideIn(
                  child: WeatherHeroCard(
                    forecast: forecast,
                    onAlertsTap: () => context.go('/alerts'),
                  ),
                ),
                const SizedBox(height: 20),
              ] else if (fieldsAsync.isLoading) ...[
                const _WeatherSkeleton(),
                const SizedBox(height: 20),
              ],
              _QuickActions(
                onSoilTest: () {
                  final field = activeField;
                  if (field == null) {
                    _addField(context);
                  } else {
                    context.push('/fields/${field.id}/soil');
                  }
                },
                onPlanner: () => context.push('/planner'),
                onWhatIf: () => context.push('/whatif'),
                onAlerts: () => context.go('/alerts'),
              ),
              const SizedBox(height: 24),
              SectionHeader(
                title: l10n.myFields,
                subtitle: fieldsAsync.value == null
                    ? l10n.myFieldsSubtitle
                    : l10n.fieldCount(fieldsAsync.value!.length),
                actionLabel: l10n.addField,
                onAction: () => _addField(context),
              ),
              const SizedBox(height: 12),
              ...fieldWidgets,
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.onSoilTest,
    required this.onPlanner,
    required this.onWhatIf,
    required this.onAlerts,
  });

  final VoidCallback onSoilTest;
  final VoidCallback onPlanner;
  final VoidCallback onWhatIf;
  final VoidCallback onAlerts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: _QuickAction(
            icon: Icons.science_outlined,
            label: l10n.quickSoilTest,
            foreground: AppColors.canopy,
            background: AppColors.canopySoft,
            onTap: onSoilTest,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickAction(
            icon: Icons.savings_outlined,
            label: l10n.quickPlanner,
            foreground: AppColors.warning,
            background: AppColors.sunSoft,
            onTap: onPlanner,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickAction(
            icon: Icons.tune_rounded,
            label: l10n.quickWhatIf,
            foreground: AppColors.water,
            background: AppColors.waterSoft,
            onTap: onWhatIf,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _QuickAction(
            icon: Icons.notifications_active_outlined,
            label: l10n.quickAlerts,
            foreground: AppColors.danger,
            background: AppColors.dangerSoft,
            onTap: onAlerts,
          ),
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.background,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color foreground;
  final Color background;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 86,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.lineSoft),
          boxShadow: [
            BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.035),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: foreground),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                height: 1.2,
                fontWeight: FontWeight.w600,
                color: AppColors.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeatherSkeleton extends StatelessWidget {
  const _WeatherSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 228,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.lineSoft),
      ),
      child: const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: AppColors.canopy,
          ),
        ),
      ),
    );
  }
}

class _FieldsLoading extends StatelessWidget {
  const _FieldsLoading();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 3; i++)
          Container(
            height: 100,
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.lineSoft),
            ),
          ),
      ],
    );
  }
}
