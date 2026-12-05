/// Converts a single dictated decimal to the manual form's numeric format.
/// Rejects extra numbers or text so a transcript cannot combine readings.
String? dictatedSoilNumber(String transcript) {
  const banglaDigits = '০১২৩৪৫৬৭৮৯';
  const englishWords = [
    'zero',
    'one',
    'two',
    'three',
    'four',
    'five',
    'six',
    'seven',
    'eight',
    'nine',
  ];
  const banglaWords = [
    'শূন্য',
    'এক',
    'দুই',
    'তিন',
    'চার',
    'পাঁচ',
    'ছয়',
    'সাত',
    'আট',
    'নয়',
  ];
  final normalized = transcript
      .trim()
      .toLowerCase()
      .replaceAllMapped(
        RegExp(r'[০-৯]'),
        (match) => banglaDigits.indexOf(match[0]!).toString(),
      )
      .replaceFirst(RegExp(r'^(?:minus|মাইনাস|ঋণাত্মক)\s+'), '-')
      .replaceAll(RegExp(r'\s+(?:point|decimal|দশমিক)\s+'), '.')
      .replaceAll(',', '.')
      .replaceAllMapped(RegExp(r'[^0-9.\s-]+'), (match) {
        final word = match[0]!;
        final englishDigit = englishWords.indexOf(word);
        if (englishDigit >= 0) return englishDigit.toString();
        final banglaDigit = banglaWords.indexOf(word.replaceAll('য়', 'য়'));
        return banglaDigit >= 0 ? banglaDigit.toString() : word;
      });
  return RegExp(r'^-?(?:[0-9]+(?:\.[0-9]+)?|\.[0-9]+)$').hasMatch(normalized)
      ? normalized
      : null;
}
