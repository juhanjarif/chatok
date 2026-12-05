import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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
import '../../../fields/presentation/providers/fields_providers.dart';
import '../../data/repositories/mock_crop_repository.dart';
import '../../domain/entities/crop.dart';
import '../../domain/entities/crop_recommendation.dart';
import '../advice_labels.dart';
import '../providers/advice_providers.dart';

class CropDetailsPage extends ConsumerWidget {
  const CropDetailsPage({super.key, required this.cropId});

  final String cropId;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/advice');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final crop = ref.watch(cropByIdProvider(cropId));
    final field = ref.watch(selectedFieldProvider);
    final recommendation = field == null
        ? null
        : ref.watch(
            cropRecommendationProvider((fieldId: field.id, cropId: cropId)),
          );

    if (crop == null) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  children: [
                    RoundIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: l10n.back,
                      onPressed: () => _back(context),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: EmptyState(
                    icon: Icons.eco_outlined,
                    title: l10n.cropDetails,
                    message: l10n.noCropsInSeason,
                  ),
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
                      l10n.cropDetails,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                children: [
                  _CropHero(crop: crop, recommendation: recommendation),
                  if (recommendation != null) ...[
                    const SizedBox(height: 20),
                    SectionHeader(title: l10n.whyThisCrop),
                    const SizedBox(height: 8),
                    _ReasonsCard(recommendation: recommendation),
                  ],
                  const SizedBox(height: 18),
                  SectionHeader(title: l10n.suitableVarieties),
                  const SizedBox(height: 8),
                  _VarietiesCard(crop: crop),
                  const SizedBox(height: 18),
                  SectionHeader(title: l10n.estimatedEconomics),
                  const SizedBox(height: 8),
                  _EconomicsCard(crop: crop),
                  const SizedBox(height: 16),
                  InfoBanner(
                    title: l10n.uncertainty,
                    message: l10n.uncertaintyBody,
                    tone: StatusTone.caution,
                    icon: Icons.info_outline_rounded,
                  ),
                  const SizedBox(height: 12),
                  _SourcesCard(crop: crop),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CropHero extends StatelessWidget {
  const _CropHero({required this.crop, required this.recommendation});

  final Crop crop;
  final CropRecommendation? recommendation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final band = recommendation?.band;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        boxShadow: [
          BoxShadow(
            color: AppColors.canopyDeep.withValues(alpha: 0.24),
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
                Row(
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
                      child: Text(
                        crop.category.localized(context),
                        style: const TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (band != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(
                          recommendationBandLabel(context, band),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  crop.name.localized(context),
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    letterSpacing: -0.4,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      Icons.event_outlined,
                      size: 12,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${crop.plantingWindow.localized(context)} · '
                        '${AppFormatters.days(context, crop.durationDays)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  cropSeasonLabel(context, crop.season),
                  style: TextStyle(
                    fontSize: 9,
                    color: Colors.white.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 76,
                  height: 76,
                  child: CircularProgressIndicator(
                    value: (recommendation?.score ?? 0) / 100,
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
                      recommendation == null
                          ? '—'
                          : AppFormatters.number(
                              context,
                              recommendation!.score,
                            ),
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.matchScore,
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
    );
  }
}

class _ReasonsCard extends StatelessWidget {
  const _ReasonsCard({required this.recommendation});

  final CropRecommendation recommendation;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          for (var i = 0; i < recommendation.factors.length; i++) ...[
            _ReasonRow(factor: recommendation.factors[i]),
            if (i != recommendation.factors.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(height: 1),
              ),
          ],
        ],
      ),
    );
  }
}

class _ReasonRow extends StatelessWidget {
  const _ReasonRow({required this.factor});

  final ScoreFactor factor;

  @override
  Widget build(BuildContext context) {
    final positive = factor.impact == FactorImpact.positive;
    final negative = factor.impact == FactorImpact.negative;
    final color = positive
        ? AppColors.success
        : negative
        ? AppColors.danger
        : AppColors.info;
    final background = positive
        ? AppColors.successSoft
        : negative
        ? AppColors.dangerSoft
        : AppColors.infoSoft;
    final icon = positive
        ? Icons.check_rounded
        : negative
        ? Icons.priority_high_rounded
        : Icons.info_outline_rounded;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 14, color: color),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            factor.message.localized(context),
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: AppColors.ink,
            ),
          ),
        ),
        if (factor.points != 0) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(AppRadius.pill),
            ),
            child: Text(
              AppFormatters.number(context, factor.points),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _VarietiesCard extends StatelessWidget {
  const _VarietiesCard({required this.crop});

  final Crop crop;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          for (var i = 0; i < crop.varieties.length; i++) ...[
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: AppColors.canopySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.eco_outlined,
                    size: 16,
                    color: AppColors.canopy,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        crop.varieties[i].name.localized(context),
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.ink,
                        ),
                      ),
                      Text(
                        crop.varieties[i].trait.localized(context),
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i != crop.varieties.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(height: 1),
              ),
          ],
        ],
      ),
    );
  }
}

class _EconomicsCard extends StatelessWidget {
  const _EconomicsCard({required this.crop});

  final Crop crop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final economics = crop.economics;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: StatusChip(
              label: l10n.assumptionTag,
              tone: StatusTone.caution,
              icon: Icons.info_outline_rounded,
              dense: true,
            ),
          ),
          const SizedBox(height: 6),
          _MoneyRow(
            label: l10n.costRange,
            low: economics.costPerDecimal.low,
            high: economics.costPerDecimal.high,
            color: AppColors.ink,
          ),
          const SizedBox(height: 10),
          _MoneyRow(
            label: l10n.incomeRange,
            low: economics.incomePerDecimal.low,
            high: economics.incomePerDecimal.high,
            color: AppColors.ink,
          ),
          const SizedBox(height: 10),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.profitRange,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.inkMuted,
                  ),
                ),
              ),
              Text(
                AppFormatters.money(context, economics.likelyProfitPerDecimal),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            l10n.assumptionsNote,
            style: const TextStyle(
              fontSize: 9,
              height: 1.4,
              color: AppColors.inkFaint,
            ),
          ),
        ],
      ),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({
    required this.label,
    required this.low,
    required this.high,
    required this.color,
  });

  final String label;
  final int low;
  final int high;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 10.5, color: AppColors.inkMuted),
          ),
        ),
        Text(
          '${AppFormatters.money(context, low)} – '
          '${AppFormatters.money(context, high)}',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _SourcesCard extends StatelessWidget {
  const _SourcesCard({required this.crop});

  final Crop crop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.dataSources, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          _SourceRow(
            text:
                crop.requirements.sourceRef ==
                    MockCropRepository.requirementsSource
                ? l10n.cropRequirementsSource
                : crop.requirements.sourceRef,
          ),
          const SizedBox(height: 6),
          _SourceRow(
            text: crop.economics.sourceRef == MockCropRepository.economicsSource
                ? l10n.cropEconomicsSource
                : crop.economics.sourceRef,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.assumptionsNote,
            style: const TextStyle(
              fontSize: 9,
              height: 1.4,
              color: AppColors.inkFaint,
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceRow extends StatelessWidget {
  const _SourceRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.menu_book_outlined,
          size: 13,
          color: AppColors.inkMuted,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 9.5,
              height: 1.4,
              color: AppColors.inkMuted,
            ),
          ),
        ),
      ],
    );
  }
}
