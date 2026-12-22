import '../../domain/entities/ayah.dart';

class AyahModel extends Ayah {
  const AyahModel({
    required super.number,
    required super.text,
    required super.numberInSurah,
    required super.juz,
    required super.manzil,
    required super.page,
    required super.ruku,
    required super.hizbQuarter,
    super.surahNumber,
    super.surahName,
    super.surahEnglishName,
    super.surahEnglishNameTranslation,
  });

  factory AyahModel.fromJson(Map<String, dynamic> json) {
    final surahJson = json['surah'] is Map<String, dynamic>
        ? json['surah'] as Map<String, dynamic>
        : null;
    return AyahModel(
      number: json['number'] ?? 0,
      text: json['text'] ?? '',
      numberInSurah: json['numberInSurah'] ?? 0,
      juz: json['juz'] ?? 1,
      manzil: json['manzil'] ?? 1,
      page: json['page'] ?? 1,
      ruku: json['ruku'] ?? 1,
      hizbQuarter: json['hizbQuarter'] ?? 1,
      surahNumber: surahJson?['number'] ?? 0,
      surahName: surahJson?['name'] ?? '',
      surahEnglishName: surahJson?['englishName'] ?? '',
      surahEnglishNameTranslation: surahJson?['englishNameTranslation'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'text': text,
      'numberInSurah': numberInSurah,
      'juz': juz,
      'manzil': manzil,
      'page': page,
      'ruku': ruku,
      'hizbQuarter': hizbQuarter,
    };
  }
}
