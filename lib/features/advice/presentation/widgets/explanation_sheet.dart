import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../alerts/presentation/alert_labels.dart';
import '../../../alerts/presentation/providers/alerts_providers.dart';
import '../../../fields/domain/entities/field.dart';
import '../../../fields/presentation/utils/demo_field_labels.dart';
import '../../../soil/domain/entities/soil_reading.dart';
import '../../../weather/domain/entities/weather_forecast.dart';
import '../../domain/entities/crop_recommendation.dart';
import '../providers/advice_providers.dart';

class ExplanationSheet extends ConsumerStatefulWidget {
  const ExplanationSheet({
    super.key,
    required this.field,
    required this.reading,
    required this.forecast,
    required this.recommendations,
  });

  final Field field;
  final SoilReading reading;
  final WeatherForecast forecast;
  final List<CropRecommendation> recommendations;

  @override
  ConsumerState<ExplanationSheet> createState() => _ExplanationSheetState();
}

enum _ExplanationQuestion { why, nextSteps, compare }

class _ExplanationSheetState extends ConsumerState<ExplanationSheet> {
  late Future<String> _explanation;
  String? _languageCode;
  _ExplanationQuestion _question = _ExplanationQuestion.why;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final languageCode = Localizations.localeOf(context).languageCode;
    if (_languageCode == languageCode) return;
    _languageCode = languageCode;
    _explanation = ref
        .read(explanationServiceProvider)
        .explain(
          fieldName: widget.field.displayName(context),
          reading: widget.reading,
          forecast: widget.forecast,
          recommendations: widget.recommendations,
          languageCode: languageCode,
        );
  }

  String _fallbackText(BuildContext context) {
    final l10n = context.l10n;
    final buff = StringBuffer();
    if (widget.recommendations.isEmpty) return l10n.noCropsInSeason;
    for (final recommendation in widget.recommendations.take(3)) {
      if (buff.isNotEmpty) buff.write('\n\n');
      buff.write(
        '${recommendation.crop.name.localized(context)} — '
        '${AppFormatters.number(context, recommendation.score)}/'
        '${AppFormatters.number(context, 100)}. ',
      );
      buff.write(
        recommendation.factors
            .take(2)
            .map((factor) => factor.message.localized(context))
            .join(' '),
      );
    }
    return buff.toString();
  }

  Widget _why(BuildContext context) {
    final l10n = context.l10n;
    return FutureBuilder<String>(
      future: _explanation,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              Text(l10n.aiThinking),
            ],
          );
        }
        final answer = snapshot.data?.trim();
        final hasAnswer =
            !snapshot.hasError && answer != null && answer.isNotEmpty;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!hasAnswer) ...[
              InfoBanner(
                message: l10n.aiFallbackNote,
                tone: StatusTone.caution,
                icon: Icons.cloud_off_outlined,
              ),
              const SizedBox(height: 12),
            ],
            Text(
              hasAnswer ? answer : _fallbackText(context),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        );
      },
    );
  }

  Widget _nextSteps(BuildContext context) {
    final l10n = context.l10n;
    final alerts = ref.watch(alertsForFieldProvider(widget.field.id));
    final alert = alerts.firstOrNull;
    final crop = widget.recommendations.firstOrNull?.crop;
    final steps = [
      if (alert != null) ...alertActions(context, alert.type),
      if (widget.reading.isSimulated) l10n.explainCheckReading,
      if (crop != null)
        l10n.explainNextPlanting(
          crop.name.localized(context),
          crop.plantingWindow.localized(context),
        ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (alert != null)
          InfoBanner(
            title: l10n.explainPriorityAlert,
            message:
                '${alertTypeLabel(context, alert.type)} · '
                '${alertWindow(context, alert)}\n'
                '${alertDescription(context, alert)}',
            tone: alertSeverityTone(alert.severity),
            icon: alertTypeIcon(alert.type),
          )
        else
          Text(l10n.explainNoAlerts),
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${AppFormatters.number(context, i + 1)}.',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(steps[i])),
              ],
            ),
          ),
      ],
    );
  }

  Widget _compare(BuildContext context) {
    final l10n = context.l10n;
    if (widget.recommendations.length < 2) {
      return Text(l10n.explainNoComparison);
    }

    final first = widget.recommendations.first;
    final second = widget.recommendations[1];
    final difference = first.score - second.score;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          difference == 0
              ? l10n.explainEqualScores
              : l10n.explainScoreLead(
                  (difference > 0 ? first : second).crop.name.localized(
                    context,
                  ),
                  l10n.explainScorePoints(difference.abs()),
                ),
        ),
        for (final result in [first, second])
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: _ComparisonCrop(result: result),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FractionallySizedBox(
      heightFactor: 0.78,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.line,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 10),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.water, AppColors.canopy],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      size: 19,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.aiExplanation,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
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
                  RoundIconButton(
                    icon: Icons.close_rounded,
                    size: 34,
                    bordered: false,
                    background: AppColors.surfaceAlt,
                    tooltip: l10n.close,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final (question, label) in [
                        (_ExplanationQuestion.why, l10n.explainWhyCrop),
                        (_ExplanationQuestion.nextSteps, l10n.explainNextSteps),
                        (
                          _ExplanationQuestion.compare,
                          l10n.explainCompareCrops,
                        ),
                      ])
                        ChoiceChip(
                          label: Text(label),
                          selected: _question == question,
                          onSelected: (selected) {
                            if (selected) setState(() => _question = question);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  switch (_question) {
                    _ExplanationQuestion.why => _why(context),
                    _ExplanationQuestion.nextSteps => _nextSteps(context),
                    _ExplanationQuestion.compare => _compare(context),
                  },
                  const SizedBox(height: 18),
                  InfoBanner(
                    message: widget.reading.isSimulated
                        ? l10n.explainDemoWeatherSoil
                        : l10n.explainDemoForecast,
                    tone: StatusTone.neutral,
                    icon: Icons.science_outlined,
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

class _ComparisonCrop extends StatelessWidget {
  const _ComparisonCrop({required this.result});

  final CropRecommendation result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return AppCard(
      color: AppColors.surfaceAlt,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.crop.name.localized(context),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.matchScore} · '
            '${AppFormatters.number(context, result.score)}/'
            '${AppFormatters.number(context, 100)}',
          ),
          Text(
            '${l10n.plantingWindow} · '
            '${result.crop.plantingWindow.localized(context)}',
          ),
          for (final (label, factor) in [
            (l10n.explainStrengthLabel, result.strongestStrength),
            (l10n.explainConcernLabel, result.strongestConcern),
          ])
            if (factor != null) ...[
              const SizedBox(height: 8),
              Text(label, style: theme.textTheme.titleSmall),
              Text(factor.message.localized(context)),
            ],
        ],
      ),
    );
  }
}
