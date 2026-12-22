import '../../../../core/usecases/usecase.dart';
import '../entities/surah.dart';
import '../repositories/quran_repository.dart';

class GetSurahs implements UseCase<List<Surah>, NoParams> {
  final QuranRepository repository;

  GetSurahs(this.repository);

  @override
  Future<List<Surah>> call(NoParams params) async {
    return await repository.getSurahs();
  }
}
