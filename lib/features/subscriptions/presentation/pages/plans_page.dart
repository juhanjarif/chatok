import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/language_pill_button.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

String _taka(BuildContext context, int amount) =>
    '৳${AppFormatters.number(context, amount)}';

class PlansPage extends ConsumerWidget {
  const PlansPage({super.key});

  void _getStarted(BuildContext context, WidgetRef ref) {
    if (ref.read(sessionProvider).isAuthenticated) {
      context.go('/fields');
      return;
    }
    ref.read(sessionProvider.notifier).completeOnboarding();
    context.go('/sign-in');
  }

  void _showPlusPreview(BuildContext context) {
    final l10n = context.l10n;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.planPlusComingSoon),
        content: Text(l10n.planPlusPreviewBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: l10n.back,
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                        return;
                      }
                      context.go(
                        ref.read(sessionProvider).isAuthenticated
                            ? '/more'
                            : '/onboarding',
                      );
                    },
                  ),
                  const LanguagePillButton(),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.plansTitle,
                      style: theme.textTheme.headlineLarge,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l10n.plansPreviewNote,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 22),
                  _PlanComparison(
                    cards: [
                      _PlanCard(
                        name: l10n.planFree,
                        tagline: l10n.planFreeTagline,
                        description: l10n.planFreeDescription,
                        monthlyPrice: 0,
                        billingNote: l10n.planFreeForever,
                        actionLabel: l10n.getStarted,
                        action: () => _getStarted(context, ref),
                        features: [
                          l10n.planOnePlot(1),
                          l10n.planSoilHealth,
                          l10n.planCropSuggestions,
                          l10n.planWeatherForecast,
                          l10n.planClimateAlerts,
                          l10n.planBasicProfit,
                          l10n.planLimitedSimulation,
                        ],
                      ),
                      _PlanCard(
                        name: l10n.planPlus,
                        tagline: l10n.planPlusTagline,
                        description: l10n.planPlusDescription,
                        monthlyPrice: 99,
                        billingNote: l10n.planAnnualPrice(_taka(context, 999)),
                        recommended: true,
                        actionLabel: l10n.planUpgradePlus,
                        actionNote: l10n.planPlusComingSoon,
                        action: () => _showPlusPreview(context),
                        features: [
                          l10n.planIncludesFree,
                          l10n.planPlotLimit(5),
                          l10n.planUnlimitedSimulation,
                          l10n.planDetailedProfit,
                          l10n.planUnlimitedLandPlanning,
                        ],
                        upcomingFeatures: [
                          l10n.planAiAllowance(50),
                          l10n.planSoilCropHistory(12),
                          l10n.planReminders,
                        ],
                      ),
                      _PlanCard(
                        name: l10n.planPremium,
                        tagline: l10n.planPremiumTagline,
                        description: l10n.planPremiumDescription,
                        monthlyPrice: 249,
                        billingNote: l10n.planAnnualPrice(_taka(context, 2490)),
                        actionLabel: l10n.comingSoon,
                        features: [
                          l10n.planIncludesPlus,
                          l10n.planPlotLimit(25),
                        ],
                        upcomingFeatures: [
                          l10n.planSatelliteMonitoring,
                          l10n.planMultiSeason,
                          l10n.planAdvancedClimate,
                          l10n.planAiAllowance(200),
                          l10n.planFarmHistory(36),
                          l10n.planFarmReports,
                        ],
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

class _PlanComparison extends StatefulWidget {
  const _PlanComparison({required this.cards});

  final List<Widget> cards;

  @override
  State<_PlanComparison> createState() => _PlanComparisonState();
}

class _PlanComparisonState extends State<_PlanComparison> {
  final _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const gap = 16.0;
    final gaps = gap * (widget.cards.length - 1);
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxWidth;
        final minimum = math.min(292.0, available);
        final equalWidth = (available - gaps) / widget.cards.length;
        final needsScroll = equalWidth < minimum;
        final width = needsScroll ? minimum : equalWidth;
        final row = IntrinsicHeight(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: [
              for (final card in widget.cards)
                SizedBox(
                  width: width,
                  child: Semantics(
                    container: true,
                    explicitChildNodes: true,
                    child: card,
                  ),
                ),
            ],
          ),
        );
        if (!needsScroll) return row;

        final scrollBehavior = ScrollConfiguration.of(context);
        return ScrollConfiguration(
          behavior: scrollBehavior.copyWith(
            scrollbars: false,
            dragDevices: {
              ...scrollBehavior.dragDevices,
              PointerDeviceKind.mouse,
            },
          ),
          child: Scrollbar(
            controller: _controller,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(bottom: 16),
              child: row,
            ),
          ),
        );
      },
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.name,
    required this.tagline,
    required this.description,
    required this.monthlyPrice,
    required this.billingNote,
    required this.actionLabel,
    required this.features,
    this.upcomingFeatures = const [],
    this.recommended = false,
    this.actionNote,
    this.action,
  });

  final String name;
  final String tagline;
  final String description;
  final int monthlyPrice;
  final String billingNote;
  final String actionLabel;
  final List<String> features;
  final List<String> upcomingFeatures;
  final bool recommended;
  final String? actionNote;
  final VoidCallback? action;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final price = _taka(context, monthlyPrice);
    final monthly = l10n.planMonthlyPrice(price);
    final amountStart = monthly.indexOf(price);
    final amountEnd = amountStart + price.length;

    return AppCard(
      padding: EdgeInsets.zero,
      radius: AppRadius.xl,
      border: recommended
          ? Border.all(color: AppColors.canopy, width: 1.5)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ColoredBox(
            color: recommended ? AppColors.canopySoft : AppColors.surfaceAlt,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Semantics(
                        container: true,
                        header: true,
                        child: Text(name, style: text.titleLarge),
                      ),
                      if (recommended)
                        StatusChip(
                          label: l10n.planRecommended,
                          tone: StatusTone.brand,
                          icon: Icons.star_rounded,
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text.rich(
                    TextSpan(
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.inkMuted,
                      ),
                      children: [
                        TextSpan(text: monthly.substring(0, amountStart)),
                        TextSpan(
                          text: price,
                          style: text.displaySmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.canopyDeep,
                          ),
                        ),
                        TextSpan(text: monthly.substring(amountEnd)),
                      ],
                    ),
                    semanticsLabel: monthly,
                  ),
                  Text(
                    billingNote,
                    style: text.titleSmall?.copyWith(
                      color: AppColors.canopyDeep,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 15, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(tagline, style: text.titleMedium),
                const SizedBox(height: 3),
                Text(description, style: text.bodyMedium),
                const SizedBox(height: 13),
                AppButton(
                  label: actionLabel,
                  onPressed: action,
                  variant: recommended
                      ? AppButtonVariant.primary
                      : AppButtonVariant.soft,
                  icon: action == null
                      ? Icons.schedule_rounded
                      : Icons.arrow_forward_rounded,
                  height: 48,
                ),
                if (actionNote case final note?)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      note,
                      textAlign: TextAlign.center,
                      style: text.bodySmall,
                    ),
                  ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                const SizedBox(height: 8),
                for (final feature in features) _FeatureRow(label: feature),
                for (final feature in upcomingFeatures)
                  _FeatureRow(label: feature, isUpcoming: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.label, this.isUpcoming = false});

  final String label;
  final bool isUpcoming;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              isUpcoming ? Icons.schedule_rounded : Icons.check_rounded,
              size: 17,
              color: isUpcoming ? AppColors.inkMuted : AppColors.canopy,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: text.bodyMedium),
                if (isUpcoming)
                  Text(
                    context.l10n.comingSoon,
                    style: text.labelSmall?.copyWith(color: AppColors.inkMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
