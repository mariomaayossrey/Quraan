import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_constants.dart';
import '../models/surah_model.dart';
import '../models/ayah_model.dart';

abstract class QuranRemoteDataSource {
  Future<List<SurahModel>> getSurahs();
  Future<List<AyahModel>> getSurahDetails(int surahNumber);
  Future<List<AyahModel>> getQuranPage(int pageNumber);
}

class QuranRemoteDataSourceImpl implements QuranRemoteDataSource {
  final ApiClient apiClient;

  QuranRemoteDataSourceImpl(this.apiClient);

  @override
  Future<List<SurahModel>> getSurahs() async {
    final data = await apiClient.get(ApiConstants.getSurahsUrl());
    if (data is List) {
      return data.map((json) => SurahModel.fromJson(json)).toList();
    }
    return [];
  }

  @override
  Future<List<AyahModel>> getSurahDetails(int surahNumber) async {
    final data = await apiClient.get(ApiConstants.getSurahDetailsUrl(surahNumber));
    if (data != null && data['ayahs'] is List) {
      final List ayahsJson = data['ayahs'];
      return ayahsJson.map((json) => AyahModel.fromJson(json)).toList();
    }
    return [];
  }

  @override
  Future<List<AyahModel>> getQuranPage(int pageNumber) async {
    final data = await apiClient.get(ApiConstants.getQuranPageUrl(pageNumber));
    if (data != null && data['ayahs'] is List) {
      final List ayahsJson = data['ayahs'];
      return ayahsJson.map((json) => AyahModel.fromJson(json)).toList();
    }
    return [];
  }
}
