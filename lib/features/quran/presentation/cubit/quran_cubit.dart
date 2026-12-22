import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/surah.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/entities/last_read.dart';
import '../../domain/usecases/get_surahs.dart';
import '../../domain/usecases/get_surah_details.dart';
import '../../domain/usecases/get_quran_page.dart';
import '../../domain/usecases/manage_last_read.dart';
import '../../domain/usecases/manage_favorites.dart';
import 'quran_state.dart';

class QuranCubit extends Cubit<QuranState> {
  final GetSurahs getSurahsUseCase;
  final GetSurahDetails getSurahDetailsUseCase;
  final GetQuranPage getQuranPageUseCase;
  final ManageLastRead manageLastReadUseCase;
  final ManageFavorites manageFavoritesUseCase;

  List<Surah> _cachedSurahs = [];
  LastRead? _cachedLastRead;
  final Map<int, List<Ayah>> _cachedPages = {};

  QuranCubit({
    required this.getSurahsUseCase,
    required this.getSurahDetailsUseCase,
    required this.getQuranPageUseCase,
    required this.manageLastReadUseCase,
    required this.manageFavoritesUseCase,
  }) : super(QuranInitialState());

  Future<void> loadHomeScreen() async {
    emit(QuranLoadingState());
    try {
      final surahs = await getSurahsUseCase(const NoParams());
      _cachedSurahs = surahs;
      _cachedLastRead = await manageLastReadUseCase.getLastRead();
      final favList = await manageFavoritesUseCase.getFavoriteSurahNumbers();

      emit(QuranLoadedState(
        allSurahs: _cachedSurahs,
        filteredSurahs: _cachedSurahs,
        selectedFilter: SurahFilter.all,
        searchQuery: '',
        lastRead: _cachedLastRead,
        favoriteSurahNumbers: favList.toSet(),
      ));
    } catch (e) {
      emit(QuranErrorState(e.toString()));
    }
  }

  void filterSurahs({SurahFilter? filter, String? query}) {
    if (state is! QuranLoadedState) return;
    final currentState = state as QuranLoadedState;

    final newFilter = filter ?? currentState.selectedFilter;
    final newQuery = query ?? currentState.searchQuery;

    List<Surah> result = _cachedSurahs;

    if (newFilter == SurahFilter.meccan) {
      result = result.where((s) => s.isMeccan).toList();
    } else if (newFilter == SurahFilter.medinan) {
      result = result.where((s) => s.isMedinan).toList();
    }

    if (newQuery.trim().isNotEmpty) {
      final q = newQuery.trim().toLowerCase();
      result = result.where((s) {
        return s.englishName.toLowerCase().contains(q) ||
            s.englishNameTranslation.toLowerCase().contains(q) ||
            s.name.contains(q) ||
            s.number.toString() == q;
      }).toList();
    }

    emit(currentState.copyWith(
      filteredSurahs: result,
      selectedFilter: newFilter,
      searchQuery: newQuery,
    ));
  }

  Future<void> loadSurahDetail(Surah surah) async {
    emit(SurahDetailLoadingState());
    try {
      final ayahs = await getSurahDetailsUseCase(surah.number);
      emit(SurahDetailLoadedState(surah: surah, ayahs: ayahs));
    } catch (e) {
      emit(QuranErrorState('Failed to load Surah details: ${e.toString()}'));
    }
  }

  Future<void> loadPage(int pageNumber) async {
    if (_cachedPages.containsKey(pageNumber)) {
      emit(QuranPageLoadedState(
        pageNumber: pageNumber,
        ayahs: _cachedPages[pageNumber]!,
      ));
      return;
    }

    emit(QuranPageLoadingState());
    try {
      final ayahs = await getQuranPageUseCase(pageNumber);
      _cachedPages[pageNumber] = ayahs;
      emit(QuranPageLoadedState(pageNumber: pageNumber, ayahs: ayahs));
    } catch (e) {
      emit(QuranErrorState('Failed to load Quran page: ${e.toString()}'));
    }
  }

  Future<void> updateLastRead(LastRead lastRead) async {
    await manageLastReadUseCase.saveLastRead(lastRead);
    _cachedLastRead = lastRead;
    if (state is QuranLoadedState) {
      final currentState = state as QuranLoadedState;
      emit(currentState.copyWith(lastRead: lastRead));
    }
  }

  Future<void> toggleFavoriteSurah(int surahNumber) async {
    await manageFavoritesUseCase.toggleFavoriteSurah(surahNumber);
    if (state is QuranLoadedState) {
      final currentState = state as QuranLoadedState;
      final newFavs = Set<int>.from(currentState.favoriteSurahNumbers);
      if (newFavs.contains(surahNumber)) {
        newFavs.remove(surahNumber);
      } else {
        newFavs.add(surahNumber);
      }
      emit(currentState.copyWith(favoriteSurahNumbers: newFavs));
    }
  }
}
