import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../fields/presentation/utils/demo_field_labels.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/dictation_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../core/widgets/status_chip.dart';
import '../../../fields/domain/entities/field.dart';
import '../../../fields/presentation/providers/fields_providers.dart';
import '../../../fields/presentation/widgets/field_map_canvas.dart';
import '../../data/datasources/simulated_probe.dart';
import '../../domain/entities/soil_reading.dart';
import '../dictated_soil_number.dart';
import '../providers/soil_providers.dart';
import '../soil_labels.dart';
import '../widgets/reading_summary_card.dart';

enum _InputMode { probe, manual }

class SoilTestPage extends ConsumerStatefulWidget {
  const SoilTestPage({super.key, required this.fieldId});

  final String fieldId;

  @override
  ConsumerState<SoilTestPage> createState() => _SoilTestPageState();
}

class _SoilTestPageState extends ConsumerState<SoilTestPage> {
  final _formKey = GlobalKey<FormState>();
  final _phController = TextEditingController(text: '6.8');
  final _ecController = TextEditingController(text: '1.2');
  final _moistureController = TextEditingController(text: '32');
  final _temperatureController = TextEditingController(text: '24');
  final _scrollController = ScrollController();

  _InputMode _mode = _InputMode.probe;
  ProbePreset _preset = ProbePreset.loam;
  SoilReading? _preview;
  bool _scanning = false;
  bool _saving = false;

  @override
  void dispose() {
    _phController.dispose();
    _ecController.dispose();
    _moistureController.dispose();
    _temperatureController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToResult() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/fields');
    }
  }

  void _setMode(_InputMode mode) {
    setState(() {
      _mode = mode;
      _preview = null;
    });
  }

  void _setPreset(ProbePreset preset) {
    setState(() {
      _preset = preset;
      _preview = null;
    });
  }

  Future<void> _takeSimulated() async {
    FocusScope.of(context).unfocus();
    setState(() => _scanning = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    final reading = const SimulatedProbe().read(
      fieldId: widget.fieldId,
      preset: _preset,
    );
    setState(() {
      _preview = reading;
      _scanning = false;
    });
    _scrollToResult();
  }

  String? _validateNumber(
    String? value, {
    required double min,
    required double max,
  }) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return context.l10n.validationRequired;
    final parsed = double.tryParse(text.replaceAll(',', '.'));
    if (parsed == null || parsed < min || parsed > max) {
      return context.l10n.validationRange;
    }
    return null;
  }

  Widget _manualNumber({
    required String label,
    required TextEditingController controller,
    required String hint,
    required double min,
    required double max,
  }) {
    return AppTextField(
      label: label,
      controller: controller,
      hint: hint,
      keyboardType: TextInputType.numberWithOptions(
        decimal: true,
        signed: min < 0,
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(
          min < 0 ? RegExp(r'[-0-9.]') : RegExp(r'[0-9.]'),
        ),
      ],
      suffixIcon: DictationButton(
        fieldLabel: label,
        onResult: _saving
            ? null
            : (text) {
                final number = dictatedSoilNumber(text);
                if (number == null ||
                    _validateNumber(number, min: min, max: max) != null) {
                  final l10n = context.l10n;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(
                          number == null
                              ? l10n.voiceInvalidNumber
                              : l10n.validationRange,
                        ),
                      ),
                    );
                  return;
                }
                controller.text = number;
                setState(() => _preview = null);
              },
      ),
      onChanged: (_) => setState(() => _preview = null),
      validator: (value) => _validateNumber(value, min: min, max: max),
    );
  }

  void _takeManual() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    final reading = SoilReading(
      id: 'soil-${DateTime.now().microsecondsSinceEpoch}',
      fieldId: widget.fieldId,
      ph: double.parse(_phController.text.trim().replaceAll(',', '.')),
      ecDsPerM: double.parse(_ecController.text.trim().replaceAll(',', '.')),
      moisturePct: double.parse(
        _moistureController.text.trim().replaceAll(',', '.'),
      ),
      temperatureC: double.parse(
        _temperatureController.text.trim().replaceAll(',', '.'),
      ),
      timestamp: DateTime.now(),
      source: SoilSource.manual,
    );
    setState(() => _preview = reading);
    _scrollToResult();
  }

  Future<void> _save(Field field) async {
    final reading = _preview;
    if (reading == null) return;
    setState(() => _saving = true);
    await ref.read(soilReadingsProvider.notifier).addReading(reading);
    if (!mounted) return;
    ref.read(selectedFieldIdProvider.notifier).select(field.id);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.readingSaved)));
    context.go('/advice');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final field = ref.watch(fieldByIdProvider(widget.fieldId));

    if (field == null) {
      final loading = ref.watch(fieldsProvider).isLoading;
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
                  onPressed: _goBack,
                ),
                if (loading)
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
                    onPressed: _goBack,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.soilTestTitle,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          field.displayName(context),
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
                  _FieldContext(field: field),
                  const SizedBox(height: 18),
                  Text(
                    l10n.chooseReadingMethod,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _ModeTile(
                          icon: Icons.science_outlined,
                          title: l10n.simulatedProbeTitle,
                          selected: _mode == _InputMode.probe,
                          onTap: () => _setMode(_InputMode.probe),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ModeTile(
                          icon: Icons.edit_note_rounded,
                          title: l10n.manualEntryTitle,
                          selected: _mode == _InputMode.manual,
                          onTap: () => _setMode(_InputMode.manual),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _mode == _InputMode.probe
                        ? l10n.simulatedProbeBody
                        : l10n.manualEntryBody,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(height: 1.45),
                  ),
                  const SizedBox(height: 16),
                  if (_mode == _InputMode.probe) ...[
                    InfoBanner(
                      message: l10n.simulatedNotice,
                      tone: StatusTone.caution,
                      icon: Icons.science_outlined,
                    ),
                    const SizedBox(height: 16),
                    AppSectionTitle(label: l10n.presets),
                    const SizedBox(height: 8),
                    _PresetRow(
                      presets: const [ProbePreset.saline, ProbePreset.loam],
                      selected: _preset,
                      onSelect: _setPreset,
                    ),
                    const SizedBox(height: 10),
                    _PresetRow(
                      presets: const [ProbePreset.waterlogged, ProbePreset.dry],
                      selected: _preset,
                      onSelect: _setPreset,
                    ),
                    const SizedBox(height: 18),
                    AppButton(
                      label: l10n.takeReading,
                      icon: Icons.sensors_rounded,
                      isLoading: _scanning,
                      onPressed: _scanning ? null : _takeSimulated,
                    ),
                  ] else ...[
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _manualNumber(
                                  label: l10n.ph,
                                  controller: _phController,
                                  hint: '6.0 – 7.5',
                                  min: 0,
                                  max: 14,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _manualNumber(
                                  label: '${l10n.ec} (dS/m)',
                                  controller: _ecController,
                                  hint: '0 – 20',
                                  min: 0,
                                  max: 20,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _manualNumber(
                                  label: '${l10n.moisture} (%)',
                                  controller: _moistureController,
                                  hint: '0 – 100',
                                  min: 0,
                                  max: 100,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _manualNumber(
                                  label: '${l10n.soilTemperature} (°C)',
                                  controller: _temperatureController,
                                  hint: '-10 – 60',
                                  min: -10,
                                  max: 60,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    AppButton(
                      label: l10n.takeReading,
                      icon: Icons.fact_check_outlined,
                      onPressed: _takeManual,
                    ),
                  ],
                  if (_preview == null) ...[
                    const SizedBox(height: 18),
                    InfoBanner(
                      message: l10n.decisionSupport,
                      tone: StatusTone.info,
                      icon: Icons.verified_user_outlined,
                    ),
                  ],
                  if (_preview != null) ...[
                    const SizedBox(height: 20),
                    ReadingSummaryCard(reading: _preview!),
                    const SizedBox(height: 12),
                    AppButton(
                      label: l10n.saveReading,
                      icon: Icons.save_outlined,
                      isLoading: _saving,
                      onPressed: _saving ? null : () => _save(field),
                    ),
                    const SizedBox(height: 10),
                    InfoBanner(
                      message: l10n.decisionSupport,
                      tone: StatusTone.info,
                      icon: Icons.verified_user_outlined,
                    ),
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

class _FieldContext extends StatelessWidget {
  const _FieldContext({required this.field});

  final Field field;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 48,
              height: 48,
              child: FieldMapCanvas(
                points: field.boundary,
                center: field.centroid,
                borderRadius: 12,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  field.displayName(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  '${displayFieldLocation(context, field.locationLabel)} · ${AppFormatters.areaPrimary(context, field.areaHectares)}',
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
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.icon,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 76,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected ? AppColors.canopySoft : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.canopy : AppColors.line,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.surface.withValues(alpha: 0.9)
                    : AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 17,
                color: selected ? AppColors.canopy : AppColors.inkMuted,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.canopyDeep : AppColors.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetRow extends StatelessWidget {
  const _PresetRow({
    required this.presets,
    required this.selected,
    required this.onSelect,
  });

  final List<ProbePreset> presets;
  final ProbePreset selected;
  final ValueChanged<ProbePreset> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < presets.length; i++) ...[
          if (i != 0) const SizedBox(width: 10),
          Expanded(
            child: _PresetTile(
              preset: presets[i],
              selected: selected == presets[i],
              onTap: () => onSelect(presets[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final ProbePreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = probePresetColor(preset);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.1) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? color : AppColors.line,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              probePresetIcon(preset),
              size: 18,
              color: selected ? color : AppColors.inkMuted,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                probePresetLabel(context, preset),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_circle_rounded, size: 14, color: color),
          ],
        ),
      ),
    );
  }
}
