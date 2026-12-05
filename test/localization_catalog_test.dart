import 'dart:convert';
import 'dart:io';

import 'package:chatok/l10n/generated/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _catalog(String language) =>
    jsonDecode(File('lib/l10n/app_$language.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test('both catalogs cover the same keys and placeholder names', () {
    final en = _catalog('en');
    final bn = _catalog('bn');
    final enKeys = en.keys.where((key) => !key.startsWith('@'));
    expect(
      bn.keys.where((key) => !key.startsWith('@')),
      unorderedEquals(enKeys),
    );

    // ICU parameters occur either as simple values or as selectors.
    final parameter = RegExp(
      r'\{([a-zA-Z]\w*)\s*(?=\}|,\s*(?:plural|select|selectordinal)\s*,)',
    );
    for (final key in enKeys) {
      final description = en['@$key'] as Map<String, dynamic>?;
      final placeholders = (description?['placeholders'] as Map?) ?? {};
      final names = placeholders.keys.cast<String>();
      for (final catalog in [en, bn]) {
        final actual = parameter
            .allMatches(catalog[key] as String)
            .map((match) => match[1]!)
            .toSet();
        expect(actual, unorderedEquals(names), reason: key);
      }
      final bnDescription = bn['@$key'] as Map<String, dynamic>?;
      if (bnDescription != null) {
        final bnPlaceholders = (bnDescription['placeholders'] as Map?) ?? {};
        expect(bnPlaceholders.keys, unorderedEquals(names), reason: key);
        for (final name in names) {
          expect(bnPlaceholders[name]['type'], placeholders[name]['type']);
        }
      }
    }
  });

  test(
    'shared labels are limited to names, examples and technical symbols',
    () {
      final en = _catalog('en');
      final bn = _catalog('bn');
      final sharedKeys = en.keys.where(
        (key) => !key.startsWith('@') && en[key] == bn[key],
      );
      expect(
        sharedKeys,
        unorderedEquals(['english', 'bangla', 'emailHint', 'ph']),
      );
    },
  );

  test('Bangla counts use Bangla digits', () {
    final bn = lookupAppLocalizations(const Locale('bn'));
    expect(bn.fieldCount(3), '৩টি জমি');
    expect(bn.alertsAcrossFields(1, 2), '২টি জমিতে ১টি সতর্কতা');
  });

  test('English field and alert counts handle zero, one and many', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.fieldCount(0), 'No fields');
    expect(en.fieldCount(1), '1 field');
    expect(en.fieldCount(3), '3 fields');
    expect(en.weatherAlertChip(0), 'No alerts for this field');
    expect(en.weatherAlertChip(1), '1 alert for this field');
    expect(en.weatherAlertChip(3), '3 alerts for this field');
    expect(en.alertsAcrossFields(0, 0), 'No alerts across no fields');
    expect(en.alertsAcrossFields(1, 1), '1 alert across 1 field');
    expect(en.alertsAcrossFields(3, 1), '3 alerts across 1 field');
    expect(en.alertsAcrossFields(1, 3), '1 alert across 3 fields');
  });
}
