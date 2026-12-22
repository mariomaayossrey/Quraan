import '../repositories/quran_repository.dart';

class ManageFavorites {
  final QuranRepository repository;

  ManageFavorites(this.repository);

  Future<List<int>> getFavoriteSurahNumbers() async {
    return await repository.getFavoriteSurahNumbers();
  }

  Future<void> toggleFavoriteSurah(int surahNumber) async {
    await repository.toggleFavoriteSurah(surahNumber);
  }
}
