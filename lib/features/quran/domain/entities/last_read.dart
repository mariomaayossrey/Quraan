class LastRead {
  final int surahNumber;
  final String surahEnglishName;
  final String surahArabicName;
  final String surahTranslation;
  final int ayahNumber;
  final int juz;
  final int page;
  final int ayahGlobalNumber;

  const LastRead({
    required this.surahNumber,
    required this.surahEnglishName,
    required this.surahArabicName,
    required this.surahTranslation,
    required this.ayahNumber,
    required this.juz,
    required this.page,
    this.ayahGlobalNumber = 0,
  });
}
