import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../advice/domain/entities/crop_recommendation.dart';
import '../../../advice/presentation/advice_labels.dart';
import '../../domain/entities/planner_option.dart';
import '../../domain/services/budget_choices.dart';

class BudgetAssistantCard extends StatelessWidget {
  const BudgetAssistantCard({
    super.key,
    required this.fieldName,
    required this.budget,
    required this.options,
  });

  final String fieldName;
  final int budget;
  final List<PlannerOption> options;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final choices = compareBudgetOptions(options);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 24),
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.canopySoft,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppRadius.lg),
                  topRight: Radius.circular(AppRadius.lg),
                  bottomLeft: Radius.circular(AppRadius.lg),
                  bottomRight: Radius.circular(4),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                l10n.budgetAssistantPrompt(
                  fieldName,
                  AppFormatters.money(context, budget),
                ),
                style: text.bodyMedium?.copyWith(color: AppColors.canopyDeep),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        AppCard(
          padding: const EdgeInsets.all(14),
          border: Border.all(color: AppColors.water.withValues(alpha: 0.24)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      l10n.budgetAssistantReply,
                      style: text.titleMedium,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                choices == null
                    ? l10n.budgetAssistantNoMatch
                    : l10n.budgetAssistantFound(options.length),
              ),
              if (choices != null) ...[
                const SizedBox(height: 12),
                _BudgetChoice(
                  title: _firstLabel(context, choices),
                  option: choices.lowestCost,
                  budget: budget,
                ),
                if (choices.lowestCost.crop.id !=
                    choices.highestProfit.crop.id) ...[
                  const SizedBox(height: 8),
                  _BudgetChoice(
                    title: choices.highestProfit.likelyProfit < 0
                        ? l10n.budgetAssistantSmallestLoss
                        : l10n.budgetAssistantHighestProfit,
                    option: choices.highestProfit,
                    budget: budget,
                  ),
                ],
              ],
              const SizedBox(height: 12),
              Text(
                l10n.budgetAssistantSource,
                style: text.bodySmall?.copyWith(color: AppColors.inkMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _firstLabel(BuildContext context, BudgetChoices choices) {
    final l10n = context.l10n;
    if (options.length == 1) return l10n.budgetAssistantOnly;
    if (choices.lowestCost.crop.id != choices.highestProfit.crop.id) {
      return l10n.budgetAssistantLowestCost;
    }
    return choices.lowestCost.likelyProfit < 0
        ? l10n.budgetAssistantBothLoss
        : l10n.budgetAssistantBoth;
  }
}

class _BudgetChoice extends StatelessWidget {
  const _BudgetChoice({
    required this.title,
    required this.option,
    required this.budget,
  });

  final String title;
  final PlannerOption option;
  final int budget;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final profit = option.likelyProfit;
    final band = option.fitScore >= 70
        ? RecommendationBand.goodFit
        : option.fitScore >= 45
        ? RecommendationBand.marginal
        : RecommendationBand.risky;

    return AppCard(
      color: AppColors.surfaceAlt,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: text.labelMedium?.copyWith(color: AppColors.canopy),
          ),
          const SizedBox(height: 2),
          Text(
            '${option.crop.name.localized(context)} · '
            '${recommendationBandLabel(context, band)}',
            style: text.titleSmall,
          ),
          const SizedBox(height: 5),
          Wrap(
            spacing: 12,
            runSpacing: 3,
            children: [
              Text(
                '${l10n.estimatedCost} · '
                '${AppFormatters.money(context, option.costLikely)}',
                style: text.bodySmall,
              ),
              Text(
                '${profit < 0 ? l10n.budgetAssistantEstimatedLoss : l10n.budgetAssistantEstimatedProfit} · '
                '${AppFormatters.money(context, profit.abs())}',
                style: text.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${l10n.climateRisk} · ${option.climateRisk.localized(context)}',
            style: text.bodySmall,
          ),
          if (option.costHigh > budget) ...[
            const SizedBox(height: 6),
            Text(
              l10n.budgetAssistantCostRisk(
                AppFormatters.money(context, option.costHigh),
              ),
              style: text.bodySmall?.copyWith(color: AppColors.ink),
            ),
          ],
          if (profit < 0) ...[
            const SizedBox(height: 6),
            Text(
              l10n.budgetAssistantLossNote,
              style: text.bodySmall?.copyWith(color: AppColors.danger),
            ),
          ],
        ],
      ),
    );
  }
}
