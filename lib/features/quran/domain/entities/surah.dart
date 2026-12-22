class Surah {
  final int number;
  final String name;
  final String englishName;
  final String englishNameTranslation;
  final int numberOfAyahs;
  final String revelationType; // "Meccan" or "Medinan"

  const Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.englishNameTranslation,
    required this.numberOfAyahs,
    required this.revelationType,
  });

  bool get isMeccan => revelationType.toLowerCase() == 'meccan';
  bool get isMedinan => revelationType.toLowerCase() == 'medinan';
}
