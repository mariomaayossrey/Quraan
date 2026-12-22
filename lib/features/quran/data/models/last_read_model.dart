import 'dart:convert';
import '../../domain/entities/last_read.dart';

class LastReadModel extends LastRead {
  const LastReadModel({
    required super.surahNumber,
    required super.surahEnglishName,
    required super.surahArabicName,
    required super.surahTranslation,
    required super.ayahNumber,
    required super.juz,
    required super.page,
    super.ayahGlobalNumber,
  });

  factory LastReadModel.fromEntity(LastRead entity) {
    return LastReadModel(
      surahNumber: entity.surahNumber,
      surahEnglishName: entity.surahEnglishName,
      surahArabicName: entity.surahArabicName,
      surahTranslation: entity.surahTranslation,
      ayahNumber: entity.ayahNumber,
      juz: entity.juz,
      page: entity.page,
      ayahGlobalNumber: entity.ayahGlobalNumber,
    );
  }

  factory LastReadModel.fromJson(Map<String, dynamic> json) {
    return LastReadModel(
      surahNumber: json['surahNumber'] ?? 67,
      surahEnglishName: json['surahEnglishName'] ?? 'Surah Al-Mulk',
      surahArabicName: json['surahArabicName'] ?? 'سورة الملك',
      surahTranslation: json['surahTranslation'] ?? 'The Sovereignty',
      ayahNumber: json['ayahNumber'] ?? 14,
      juz: json['juz'] ?? 29,
      page: json['page'] ?? 562,
      ayahGlobalNumber: json['ayahGlobalNumber'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'surahNumber': surahNumber,
      'surahEnglishName': surahEnglishName,
      'surahArabicName': surahArabicName,
      'surahTranslation': surahTranslation,
      'ayahNumber': ayahNumber,
      'juz': juz,
      'page': page,
      'ayahGlobalNumber': ayahGlobalNumber,
    };
  }

  String toRawJson() => json.encode(toJson());
  factory LastReadModel.fromRawJson(String str) => LastReadModel.fromJson(json.decode(str));
}
