import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/dictation_button.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/round_icon_button.dart';
import '../../domain/entities/field.dart';
import '../../domain/entities/geo_point.dart';
import '../../domain/services/geo_math.dart';
import '../providers/fields_providers.dart';
import '../widgets/field_map_canvas.dart';
import '../widgets/map_chip.dart';
import '../widgets/water_source_selector.dart';

class FieldEditorPage extends ConsumerWidget {
  const FieldEditorPage({super.key, this.fieldId});

  final String? fieldId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (fieldId == null) {
      return const _FieldEditorForm(initial: null);
    }

    final field = ref.watch(fieldByIdProvider(fieldId!));
    if (field != null) {
      return _FieldEditorForm(
        key: ValueKey(field.id),
        initial: field,
      );
    }

    final isLoading = ref.watch(fieldsProvider).isLoading;
    if (isLoading) {
      return const Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            color: AppColors.canopy,
          ),
        ),
      );
    }

    final l10n = context.l10n;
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
                    onPressed: () => context.go('/fields'),
                  ),
                ],
              ),
            ),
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
    );
  }
}

class _FieldEditorForm extends ConsumerStatefulWidget {
  const _FieldEditorForm({super.key, this.initial});

  final Field? initial;

  @override
  ConsumerState<_FieldEditorForm> createState() => _FieldEditorFormState();
}

class _FieldEditorFormState extends ConsumerState<_FieldEditorForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late List<GeoPoint> _boundary;
  late GeoPoint _center;
  late WaterSource _waterSource;
  bool _saving = false;
  bool _usedDemoLocation = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameController = TextEditingController(text: initial?.name ?? '');
    _boundary = [...?initial?.boundary];
    _center = initial?.centroid ?? GeoMath.demoCenter;
    _waterSource = initial?.waterSource ?? WaterSource.rain;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  double get _areaHectares => GeoMath.polygonAreaHectares(_boundary);

  void _goBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/fields');
    }
  }

  void _useDemoLocation() {
    setState(() {
      _center = GeoMath.demoCenter;
      _usedDemoLocation = true;
      if (_boundary.isEmpty) {
        _boundary = GeoMath.rectangle(
          center: _center,
          halfLatitude: 0.00018,
          halfLongitude: 0.0002,
        );
      }
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.gps_fixed_rounded,
                size: 16,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(context.l10n.demoLocation)),
            ],
          ),
        ),
      );
  }

  void _addPoint(GeoPoint point) {
    setState(() => _boundary = [..._boundary, point]);
  }

  void _removePoint(int index) {
    if (index < 0 || index >= _boundary.length) return;
    setState(() {
      final updated = [..._boundary];
      updated.removeAt(index);
      _boundary = updated;
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_boundary.length < 3) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppColors.warning,
            content: Text(l10n.addCornerHint),
          ),
        );
      return;
    }

    setState(() => _saving = true);
    final initial = widget.initial;
    final field = Field(
      id: initial?.id ?? 'field-${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      boundary: List<GeoPoint>.unmodifiable(_boundary),
      waterSource: _waterSource,
      locationLabel: initial?.locationLabel ?? 'Savar, Dhaka',
      createdAt: initial?.createdAt ?? DateTime.now(),
    );

    if (initial == null) {
      await ref.read(fieldsProvider.notifier).createField(field);
    } else {
      await ref.read(fieldsProvider.notifier).updateField(field);
    }

    if (!mounted) return;
    ref.read(selectedFieldIdProvider.notifier).select(field.id);
    _goBack();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final area = _areaHectares;
    final hasArea = _boundary.length >= 3;
    final title = widget.initial == null ? l10n.addField : l10n.editField;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 6),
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
                          title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          l10n.drawField,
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
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                children: [
                  Form(
                    key: _formKey,
                    child: AppTextField(
                      label: l10n.fieldName,
                      controller: _nameController,
                      hint: l10n.fieldNameHint,
                      prefixIcon: Icons.landscape_outlined,
                      suffixIcon: DictationButton(
                        fieldLabel: l10n.fieldName,
                        onResult: _saving
                            ? null
                            : (text) => _nameController.text = text,
                      ),
                      textInputAction: TextInputAction.done,
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return l10n.fieldNameRequired;
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.line),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.ink.withValues(alpha: 0.06),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SizedBox(
                      height: 300,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: FieldMapCanvas(
                              points: _boundary,
                              center: _center,
                              interactive: true,
                              borderRadius: 0,
                              onAddPoint: _addPoint,
                              onRemovePoint: _removePoint,
                            ),
                          ),
                          Positioned(
                            top: 10,
                            left: 10,
                            child: MapChip(
                              icon: Icons.map_outlined,
                              label: l10n.mapIllustration,
                            ),
                          ),
                          if (hasArea)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: MapChip(
                                icon: Icons.square_foot_rounded,
                                label: AppFormatters.areaPrimary(
                                  context,
                                  area,
                                ),
                              ),
                            ),
                          if (_usedDemoLocation)
                            Positioned(
                              bottom: 10,
                              left: 10,
                              child: MapChip(
                                icon: Icons.gps_fixed_rounded,
                                label: l10n.demoLocation,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.touch_app_outlined,
                        size: 14,
                        color: AppColors.inkMuted,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.drawFieldHint,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontSize: 10.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          label: l10n.useMyLocation,
                          icon: Icons.my_location_rounded,
                          variant: AppButtonVariant.secondary,
                          height: 46,
                          onPressed: _useDemoLocation,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: AppButton(
                          label: l10n.clearPoints,
                          icon: Icons.delete_sweep_outlined,
                          variant: AppButtonVariant.secondary,
                          height: 46,
                          onPressed: _boundary.isEmpty
                              ? null
                              : () => setState(() => _boundary = []),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  AppCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: hasArea
                                ? AppColors.canopySoft
                                : AppColors.warningSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.square_foot_rounded,
                            size: 19,
                            color: hasArea
                                ? AppColors.canopy
                                : AppColors.warning,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.areaCalculated,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.inkMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                hasArea
                                    ? AppFormatters.areaTriplet(context, area)
                                    : l10n.addCornerHint,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  fontWeight: FontWeight.w600,
                                  color: hasArea
                                      ? AppColors.ink
                                      : AppColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.waterSource,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  WaterSourceSelector(
                    selected: _waterSource,
                    onChanged: (source) =>
                        setState(() => _waterSource = source),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        child: AppButton(
          label: l10n.saveField,
          icon: Icons.check_rounded,
          isLoading: _saving,
          onPressed: _saving ? null : _save,
        ),
      ),
    );
  }
}

