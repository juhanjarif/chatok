abstract final class BengaliDigits {
  static const _digits = '০১২৩৪৫৬৭৮৯';

  static String toAscii(String input) =>
      input.replaceAllMapped(RegExp(r'[০-৯]'), (match) {
        return _digits.indexOf(match[0]!).toString();
      });

  static String convert(String input) {
    return input.replaceAllMapped(RegExp(r'[0-9]'), (match) {
      return _digits[int.parse(match[0]!)];
    });
  }
}
