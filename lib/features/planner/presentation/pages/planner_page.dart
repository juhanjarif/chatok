import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/bengali_digits.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../advice/presentation/providers/advice_providers.dart';
import '../../../fields/domain/entities/field.dart';
import '../../../fields/presentation/providers/fields_providers.dart';
import '../../../fields/presentation/utils/demo_field_labels.dart';
import '../../../fields/presentation/widgets/field_pill_switcher.dart';
import '../../../fields/presentation/widgets/water_source_selector.dart';
import '../../../soil/presentation/providers/soil_providers.dart';
import '../../../weather/presentation/providers/weather_providers.dart';
import '../../domain/entities/planner_option.dart';
import '../providers/planner_providers.dart';
import '../widgets/budget_assistant_card.dart';

class PlannerPage extends ConsumerStatefulWidget {
  const PlannerPage({super.key});

  @override
  ConsumerState<PlannerPage> createState() => _PlannerPageState();
}

class _PlannerPageState extends ConsumerState<PlannerPage> {
  final _formKey = GlobalKey<FormState>();
  final _resultsKey = GlobalKey();
  final _scrollController = ScrollController();
  late final TextEditingController _areaController;
  late final TextEditingController _budgetController;
  late WaterSource _water;
  ({String fieldId, int budget, List<PlannerOption> options})? _result;

  @override
  void initState() {
    super.initState();
    final field = ref.read(selectedFieldProvider);
    final decimals = field == null ? 20.0 : field.areaHectares * 247.105;
    _areaController = TextEditingController(text: decimals.toStringAsFixed(0));
    _budgetController = TextEditingController(text: _budgetFor(decimals));
    _water = field?.waterSource ?? WaterSource.rain;
  }

  String _budgetFor(double decimals) {
    final raw = (decimals * 1800).round();
    final rounded = ((raw + 999) ~/ 1000) * 1000;
    return (rounded < 5000 ? 5000 : rounded).toString();
  }

  @override
  void dispose() {
    _areaController.dispose();
    _budgetController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/more');
    }
  }

  String _numericInput(String? input) =>
      BengaliDigits.toAscii((input ?? '').trim());

  String? _validateArea(String? value) {
    final area = double.tryParse(_numericInput(value));
    if (area == null || !area.isFinite || area <= 0) {
      return context.l10n.validationRange;
    }
    return null;
  }

  String? _validateBudget(String? value) {
    final budget = int.tryParse(_numericInput(value));
    if (budget == null || budget <= 0) return context.l10n.validationRange;
    return null;
  }

  void _clearResults(String _) {
    if (_result != null) setState(() => _result = null);
  }

  void _selectField(String fieldId, Field field) {
    ref.read(selectedFieldIdProvider.notifier).select(fieldId);
    final decimals = field.areaHectares * 247.105;
    _areaController.text = decimals.toStringAsFixed(0);
    _budgetController.text = _budgetFor(decimals);
    setState(() {
      _water = field.waterSource;
      _result = null;
    });
  }

  void _findCrops(Field field) {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();

    final reading = ref.read(latestSoilReadingProvider(field.id));
    if (reading == null) return;
    final forecast = ref.read(
      weatherForecastProvider((
        fieldId: field.id,
        locationLabel: field.locationLabel,
      )),
    );
    final decimals = double.parse(_numericInput(_areaController.text));
    final budget = int.parse(_numericInput(_budgetController.text));
    final engine = ref.read(plannerEngineProvider);

    final options = engine.plan(
      crops: ref.read(cropsProvider),
      input: PlannerInput(
        areaHectares: decimals / 247.105,
        budget: budget,
        water: _water,
        now: DateTime.now(),
      ),
      reading: reading,
      forecast: forecast,
    );

    setState(() {
      _result = (fieldId: field.id, budget: budget, options: options);
    });
    _scrollToResults();
  }

  void _scrollToResults() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final resultsContext = _resultsKey.currentContext;
      if (resultsContext == null) return;
      Scrollable.ensureVisible(
        resultsContext,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        alignment: 0.04,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fieldsAsync = ref.watch(fieldsProvider);
    final fields = fieldsAsync.value ?? const <Field>[];
    final field = ref.watch(selectedFieldProvider);
    final result = _result?.fieldId == field?.id ? _result : null;
    final reading = field == null
        ? null
        : ref.watch(latestSoilReadingProvider(field.id));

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

    if (fields.isEmpty || field == null) {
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
                      onPressed: _back,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: EmptyState(
                    icon: Icons.landscape_outlined,
                    title: l10n.noFieldsTitle,
                    message: l10n.noFieldsBody,
                    action: AppButton(
                      label: l10n.addFirstField,
                      icon: Icons.add_rounded,
                      expand: false,
                      onPressed: () => context.push('/fields/new'),
                    ),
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
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Row(
                children: [
                  RoundIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: l10n.back,
                    onPressed: _back,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.plannerTitle,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          l10n.plannerSubtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontSize: 10.5),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  FieldPillSwitcher(
                    fields: fields,
                    selectedId: field.id,
                    onSelect: (fieldId) {
                      final selected = ref.read(fieldByIdProvider(fieldId));
                      if (selected != null) _selectField(fieldId, selected);
                    },
                  ),
                  const SizedBox(height: 16),
                  if (reading == null)
                    EmptyState(
                      icon: Icons.science_outlined,
                      title: l10n.noReading,
                      message: l10n.soilTestSubtitle,
                      action: AppButton(
                        label: l10n.testSoil,
                        icon: Icons.science_outlined,
                        expand: false,
                        onPressed: () =>
                            context.push('/fields/${field.id}/soil'),
                      ),
                    )
                  else ...[
                    AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.auto_awesome_rounded,
                                  color: AppColors.canopy,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.budgetAssistantTitle,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    label: '${l10n.landArea} (${l10n.decimal})',
                                    controller: _areaController,
                                    hint: '20',
                                    prefixIcon: Icons.square_foot_outlined,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                          decimal: true,
                                        ),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'[0-9০-৯.]'),
                                      ),
                                    ],
                                    validator: _validateArea,
                                    onChanged: _clearResults,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: AppTextField(
                                    label: '${l10n.budget} (৳)',
                                    controller: _budgetController,
                                    hint: '12000',
                                    prefixIcon:
                                        Icons.account_balance_wallet_outlined,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.allow(
                                        RegExp(r'[0-9০-৯]'),
                                      ),
                                    ],
                                    validator: _validateBudget,
                                    onChanged: _clearResults,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              l10n.waterAvailability,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const SizedBox(height: 9),
                            WaterSourceSelector(
                              selected: _water,
                              onChanged: (source) => setState(() {
                                _water = source;
                                _result = null;
                              }),
                            ),
                            const SizedBox(height: 18),
                            AppButton(
                              label: l10n.budgetAssistantSubmit,
                              icon: Icons.auto_awesome_rounded,
                              onPressed: () => _findCrops(field),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (result == null)
                      InfoBanner(
                        message: l10n.plannerEmpty,
                        tone: StatusTone.neutral,
                        icon: Icons.savings_outlined,
                      )
                    else
                      BudgetAssistantCard(
                        key: _resultsKey,
                        fieldName: field.displayName(context),
                        budget: result.budget,
                        options: result.options,
                      ),
                    const SizedBox(height: 14),
                    InfoBanner(
                      message: l10n.plannerNote,
                      tone: StatusTone.info,
                      icon: Icons.tips_and_updates_outlined,
                    ),
                    if (result != null && result.options.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      SectionHeader(title: l10n.plannerResults),
                      const SizedBox(height: 10),
                      for (var i = 0; i < result.options.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _PlannerOptionCard(
                            option: result.options[i],
                            rank: i + 1,
                          ),
                        ),
                      const SizedBox(height: 4),
                      InfoBanner(
                        message: l10n.assumptionsNote,
                        tone: StatusTone.caution,
                        icon: Icons.info_outline_rounded,
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlannerOptionCard extends StatelessWidget {
  const _PlannerOptionCard({required this.option, required this.rank});

  final PlannerOption option;
  final int rank;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final crop = option.crop;
    final bandTone = option.fitScore >= 70
        ? StatusTone.good
        : option.fitScore >= 45
        ? StatusTone.caution
        : StatusTone.danger;

    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 29,
                height: 29,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: rank == 1 ? AppColors.canopy : AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: rank == 1 ? AppColors.canopy : AppColors.line,
                  ),
                ),
                child: Text(
                  AppFormatters.number(context, rank),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: rank == 1 ? Colors.white : AppColors.inkMuted,
                  ),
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
                            crop.name.localized(context),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 6),
                        StatusChip(
                          label:
                              '${AppFormatters.number(context, option.fitScore)} ${l10n.fitScore}',
                          tone: bandTone,
                          dense: true,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${crop.category.localized(context)} · '
                      '${crop.plantingWindow.localized(context)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 13,
                color: AppColors.inkFaint,
              ),
              const SizedBox(width: 4),
              Text(
                '${l10n.daysToHarvest}: ',
                style: const TextStyle(fontSize: 10, color: AppColors.inkMuted),
              ),
              Text(
                AppFormatters.days(context, option.daysToHarvest),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _MoneyBlock(
                  label: l10n.estimatedCost,
                  value: AppFormatters.money(context, option.costLikely),
                  secondary:
                      '${AppFormatters.money(context, option.costLow)} – ${AppFormatters.money(context, option.costHigh)}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MoneyBlock(
                  label: l10n.estimatedIncome,
                  value: AppFormatters.money(context, option.incomeLikely),
                  secondary:
                      '${AppFormatters.money(context, option.incomeLow)} – ${AppFormatters.money(context, option.incomeHigh)}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.trending_up_rounded,
                size: 14,
                color: AppColors.success,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  l10n.profitRange,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.inkMuted,
                  ),
                ),
              ),
              Text(
                AppFormatters.money(context, option.likelyProfit),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 13,
                color: AppColors.warning,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${l10n.climateRisk}: ${option.climateRisk.localized(context)}',
                  style: const TextStyle(
                    fontSize: 10,
                    height: 1.4,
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

class _MoneyBlock extends StatelessWidget {
  const _MoneyBlock({
    required this.label,
    required this.value,
    required this.secondary,
  });

  final String label;
  final String value;
  final String secondary;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 9.5, color: AppColors.inkMuted),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        Text(
          secondary,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 9, color: AppColors.inkFaint),
        ),
      ],
    );
  }
}
