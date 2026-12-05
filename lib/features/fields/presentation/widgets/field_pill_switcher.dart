import 'package:flutter/material.dart';

import '../utils/demo_field_labels.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/field.dart';

class FieldPillSwitcher extends StatelessWidget {
  const FieldPillSwitcher({
    super.key,
    required this.fields,
    required this.selectedId,
    required this.onSelect,
  });

  final List<Field> fields;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final field in fields)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => onSelect(field.id),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: field.id == selectedId
                        ? AppColors.canopySoft
                        : AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: field.id == selectedId
                          ? AppColors.canopy
                          : AppColors.line,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.landscape_outlined,
                        size: 13,
                        color: field.id == selectedId
                            ? AppColors.canopy
                            : AppColors.inkMuted,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        field.displayName(context),
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: field.id == selectedId
                              ? AppColors.canopyDeep
                              : AppColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
