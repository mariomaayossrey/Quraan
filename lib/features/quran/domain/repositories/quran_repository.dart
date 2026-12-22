import '../entities/surah.dart';
import '../entities/ayah.dart';
import '../entities/last_read.dart';

abstract class QuranRepository {
  Future<List<Surah>> getSurahs();
  Future<List<Ayah>> getSurahDetails(int surahNumber);
  Future<List<Ayah>> getQuranPage(int pageNumber);
  Future<LastRead?> getLastRead();
  Future<void> saveLastRead(LastRead lastRead);
  Future<List<int>> getFavoriteSurahNumbers();
  Future<void> toggleFavoriteSurah(int surahNumber);
}
