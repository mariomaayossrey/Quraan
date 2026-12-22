import 'package:shared_preferences/shared_preferences.dart';
import '../models/last_read_model.dart';

abstract class QuranLocalDataSource {
  Future<LastReadModel?> getLastRead();
  Future<void> saveLastRead(LastReadModel lastRead);
  Future<List<int>> getFavoriteSurahNumbers();
  Future<void> toggleFavoriteSurah(int surahNumber);
}

class QuranLocalDataSourceImpl implements QuranLocalDataSource {
  static const String _lastReadKey = 'LAST_READ_KEY';
  static const String _favoritesKey = 'FAVORITES_SURAHS_KEY';

  @override
  Future<LastReadModel?> getLastRead() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_lastReadKey);
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        return LastReadModel.fromRawJson(jsonStr);
      } catch (_) {
        return _defaultLastRead();
      }
    }
    return _defaultLastRead();
  }

  @override
  Future<void> saveLastRead(LastReadModel lastRead) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lastReadKey, lastRead.toRawJson());
  }

  @override
  Future<List<int>> getFavoriteSurahNumbers() async {
    final prefs = await SharedPreferences.getInstance();
    final stringList = prefs.getStringList(_favoritesKey) ?? [];
    return stringList.map((e) => int.parse(e)).toList();
  }

  @override
  Future<void> toggleFavoriteSurah(int surahNumber) async {
    final prefs = await SharedPreferences.getInstance();
    final stringList = prefs.getStringList(_favoritesKey) ?? [];
    final surahStr = surahNumber.toString();
    if (stringList.contains(surahStr)) {
      stringList.remove(surahStr);
    } else {
      stringList.add(surahStr);
    }
    await prefs.setStringList(_favoritesKey, stringList);
  }

  LastReadModel _defaultLastRead() {
    return const LastReadModel(
      surahNumber: 67,
      surahEnglishName: 'Surah Al-Mulk',
      surahArabicName: 'سورة الملك',
      surahTranslation: 'The Sovereignty',
      ayahNumber: 14,
      juz: 29,
      page: 562,
    );
  }
}
