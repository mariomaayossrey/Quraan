import '../../domain/entities/surah.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/entities/last_read.dart';

enum SurahFilter { all, meccan, medinan }

abstract class QuranState {
  const QuranState();
}

class QuranInitialState extends QuranState {}

class QuranLoadingState extends QuranState {}

class QuranLoadedState extends QuranState {
  final List<Surah> allSurahs;
  final List<Surah> filteredSurahs;
  final SurahFilter selectedFilter;
  final String searchQuery;
  final LastRead? lastRead;
  final Set<int> favoriteSurahNumbers;

  const QuranLoadedState({
    required this.allSurahs,
    required this.filteredSurahs,
    this.selectedFilter = SurahFilter.all,
    this.searchQuery = '',
    this.lastRead,
    this.favoriteSurahNumbers = const {},
  });

  QuranLoadedState copyWith({
    List<Surah>? allSurahs,
    List<Surah>? filteredSurahs,
    SurahFilter? selectedFilter,
    String? searchQuery,
    LastRead? lastRead,
    Set<int>? favoriteSurahNumbers,
  }) {
    return QuranLoadedState(
      allSurahs: allSurahs ?? this.allSurahs,
      filteredSurahs: filteredSurahs ?? this.filteredSurahs,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      lastRead: lastRead ?? this.lastRead,
      favoriteSurahNumbers: favoriteSurahNumbers ?? this.favoriteSurahNumbers,
    );
  }
}

class QuranErrorState extends QuranState {
  final String message;
  const QuranErrorState(this.message);
}

class SurahDetailLoadingState extends QuranState {}

class SurahDetailLoadedState extends QuranState {
  final Surah surah;
  final List<Ayah> ayahs;

  const SurahDetailLoadedState({
    required this.surah,
    required this.ayahs,
  });
}

class QuranPageLoadingState extends QuranState {}

class QuranPageLoadedState extends QuranState {
  final int pageNumber;
  final List<Ayah> ayahs;

  const QuranPageLoadedState({
    required this.pageNumber,
    required this.ayahs,
  });
}
