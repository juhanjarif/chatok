import 'package:flutter/widgets.dart';

import '../../../../core/l10n/l10n_extension.dart';
import '../../domain/entities/field.dart';

extension FieldDisplayName on Field {
  String displayName(BuildContext context) => switch ((id, name)) {
    ('field-north', 'North paddy') => context.l10n.demoNorthPaddy,
    ('field-coastal', 'Coastal plot') => context.l10n.demoCoastalPlot,
    ('field-garden', 'Kitchen garden') => context.l10n.demoKitchenGarden,
    _ => name,
  };
}

String displayFieldLocation(BuildContext context, String label) =>
    switch (label) {
      'Savar, Dhaka' => context.l10n.demoSavar,
      'Batiaghata, Khulna' => context.l10n.demoBatiaghata,
      _ => label,
    };
