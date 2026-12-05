import 'package:chatok/features/soil/presentation/dictated_soil_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizes English and Bangla decimals and signed temperatures', () {
    expect(dictatedSoilNumber('6.7'), '6.7');
    expect(dictatedSoilNumber('six point seven'), '6.7');
    expect(dictatedSoilNumber('ছয় দশমিক সাত'), '6.7');
    expect(dictatedSoilNumber('মাইনাস ২ দশমিক ৫'), '-2.5');
    expect(dictatedSoilNumber('৩২,৫'), '32.5');
  });

  test('rejects ambiguous transcripts without combining numbers', () {
    expect(dictatedSoilNumber('6 7'), isNull);
    expect(dictatedSoilNumber('six seven'), isNull);
    expect(dictatedSoilNumber('pH 6 and moisture 50'), isNull);
    expect(dictatedSoilNumber('NaN'), isNull);
    expect(dictatedSoilNumber(''), isNull);
  });
}
