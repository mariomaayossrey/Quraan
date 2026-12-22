class ApiConstants {
  static const String baseUrl = 'https://api.alquran.cloud/v1';

  static String getSurahsUrl() => '$baseUrl/surah';
  static String getSurahDetailsUrl(int number) => '$baseUrl/surah/$number';
  static String getQuranPageUrl(int pageNumber) => '$baseUrl/page/$pageNumber/quran-uthmani';
}
