import '../../../../core/usecases/usecase.dart';
import '../entities/ayah.dart';
import '../repositories/quran_repository.dart';

class GetSurahDetails implements UseCase<List<Ayah>, int> {
  final QuranRepository repository;

  GetSurahDetails(this.repository);

  @override
  Future<List<Ayah>> call(int surahNumber) async {
    return await repository.getSurahDetails(surahNumber);
  }
}
