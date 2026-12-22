class ArabicUtils {
  static String toArabicDigits(int number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    String str = number.toString();
    for (int i = 0; i < english.length; i++) {
      str = str.replaceAll(english[i], arabic[i]);
    }
    return str;
  }

  static String cleanAyahText(String text) {
    return text
        .replaceAll('\ufeff', '')
        .replaceAll('\r', '')
        .replaceAll('\n', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Formats verse end marker with ornate brackets ﴿١﴾
  static String getAyahEndSymbol(int ayahNumber) {
    return ' ﴿${toArabicDigits(ayahNumber)}﴾ ';
  }
}
