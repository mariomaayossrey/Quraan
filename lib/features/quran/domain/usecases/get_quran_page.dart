import '../../../../core/usecases/usecase.dart';
import '../entities/ayah.dart';
import '../repositories/quran_repository.dart';

class GetQuranPage implements UseCase<List<Ayah>, int> {
  final QuranRepository repository;

  GetQuranPage(this.repository);

  @override
  Future<List<Ayah>> call(int pageNumber) async {
    return await repository.getQuranPage(pageNumber);
  }
}
