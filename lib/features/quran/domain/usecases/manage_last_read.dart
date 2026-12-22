import '../entities/last_read.dart';
import '../repositories/quran_repository.dart';

class ManageLastRead {
  final QuranRepository repository;

  ManageLastRead(this.repository);

  Future<LastRead?> getLastRead() async {
    return await repository.getLastRead();
  }

  Future<void> saveLastRead(LastRead lastRead) async {
    await repository.saveLastRead(lastRead);
  }
}
