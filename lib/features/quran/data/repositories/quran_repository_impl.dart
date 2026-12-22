import '../../domain/entities/surah.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/entities/last_read.dart';
import '../../domain/repositories/quran_repository.dart';
import '../datasources/quran_remote_datasource.dart';
import '../datasources/quran_local_datasource.dart';
import '../models/last_read_model.dart';

class QuranRepositoryImpl implements QuranRepository {
  final QuranRemoteDataSource remoteDataSource;
  final QuranLocalDataSource localDataSource;

  QuranRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Surah>> getSurahs() async {
    return await remoteDataSource.getSurahs();
  }

  @override
  Future<List<Ayah>> getSurahDetails(int surahNumber) async {
    return await remoteDataSource.getSurahDetails(surahNumber);
  }

  @override
  Future<List<Ayah>> getQuranPage(int pageNumber) async {
    return await remoteDataSource.getQuranPage(pageNumber);
  }

  @override
  Future<LastRead?> getLastRead() async {
    return await localDataSource.getLastRead();
  }

  @override
  Future<void> saveLastRead(LastRead lastRead) async {
    final model = LastReadModel.fromEntity(lastRead);
    await localDataSource.saveLastRead(model);
  }

  @override
  Future<List<int>> getFavoriteSurahNumbers() async {
    return await localDataSource.getFavoriteSurahNumbers();
  }

  @override
  Future<void> toggleFavoriteSurah(int surahNumber) async {
    await localDataSource.toggleFavoriteSurah(surahNumber);
  }
}
