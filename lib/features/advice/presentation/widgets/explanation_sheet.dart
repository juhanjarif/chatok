import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/status_chip.dart';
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

class _ExplanationSheetState extends ConsumerState<ExplanationSheet> {
  late Future<String> _explanation;
  String? _languageCode;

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
    final buff = StringBuffer(l10n.aiFallbackNote);
    for (final recommendation in widget.recommendations.take(3)) {
      buff.write('\n\n');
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
              child: FutureBuilder<String>(
                future: _explanation,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const SizedBox(
                            width: 26,
                            height: 26,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: AppColors.canopy,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            l10n.aiThinking,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  final text = snapshot.hasError
                      ? _fallbackText(context)
                      : (snapshot.data ?? _fallbackText(context));

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (snapshot.hasError) ...[
                          InfoBanner(
                            message: l10n.aiFallbackNote,
                            tone: StatusTone.caution,
                            icon: Icons.cloud_off_outlined,
                          ),
                          const SizedBox(height: 12),
                        ],
                        Text(
                          text,
                          style: const TextStyle(
                            fontSize: 13.5,
                            height: 1.65,
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 18),
                        InfoBanner(
                          message: l10n.prototypeNotice,
                          tone: StatusTone.neutral,
                          icon: Icons.science_outlined,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
