import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/surah.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/entities/last_read.dart';
import '../cubit/quran_cubit.dart';
import '../cubit/quran_state.dart';
import '../widgets/quran_page_view_widget.dart';

class SurahDetailScreen extends StatefulWidget {
  final Surah surah;

  const SurahDetailScreen({super.key, required this.surah});

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  late PageController _pageController;
  int _currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    context.read<QuranCubit>().loadSurahDetail(widget.surah);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Groups verses by their authentic Quran page number, or chunks into pages of 7 verses
  List<List<Ayah>> _partitionAyahsIntoPages(List<Ayah> ayahs) {
    if (ayahs.isEmpty) return [];

    final Map<int, List<Ayah>> pageMap = {};
    for (final ayah in ayahs) {
      pageMap.putIfAbsent(ayah.page, () => []).add(ayah);
    }

    // If API returned same page for all ayahs or long single page, chunk into pages of 7 ayahs
    if (pageMap.keys.length == 1 && ayahs.length > 7) {
      final List<List<Ayah>> pages = [];
      for (int i = 0; i < ayahs.length; i += 7) {
        pages.add(
          ayahs.sublist(i, (i + 7 > ayahs.length) ? ayahs.length : i + 7),
        );
      }
      return pages;
    }

    return pageMap.values.toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.surah.englishName,
              style: AppTypography.titleMedium.copyWith(fontSize: 18),
            ),
            Text(
              '${widget.surah.englishNameTranslation} • ${widget.surah.numberOfAyahs} Verses',
              style: AppTypography.bodySm.copyWith(fontSize: 11),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(
                widget.surah.name,
                style: AppTypography.arabicMd.copyWith(
                  fontSize: 20,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<QuranCubit, QuranState>(
        builder: (context, state) {
          if (state is SurahDetailLoadingState) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          if (state is SurahDetailLoadedState) {
            final pages = _partitionAyahsIntoPages(state.ayahs);
            if (pages.isEmpty) {
              return const Center(child: Text('No verses found'));
            }

            return Column(
              children: [
                // Top Surah Header Card
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, Color(0xFF9E3E26)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.surah.englishName,
                            style: AppTypography.titleMedium.copyWith(
                              color: Colors.white,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            '${widget.surah.englishNameTranslation} • ${widget.surah.revelationType}',
                            style: AppTypography.bodySm.copyWith(
                              color: Colors.white.withValues(alpha: 0.85),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        widget.surah.name,
                        style: AppTypography.arabicMd.copyWith(
                          color: Colors.white,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                ),

                // Bismillah Banner (for non-Fatiha & non-Tawbah on Page 1)
                if (_currentPageIndex == 0 && widget.surah.number != 9 && widget.surah.number != 1)
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.secondary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                        style: AppTypography.arabicLg.copyWith(
                          color: AppColors.primary,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ),

                // Swipable PageView for limited verses per page
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: pages.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPageIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final pageAyahs = pages[index];
                      return SingleChildScrollView(
                        child: QuranPageViewWidget(
                          ayahs: pageAyahs,
                          surahName: widget.surah.englishName,
                          onAyahTap: (ayah) {
                            final lastRead = LastRead(
                              surahNumber: widget.surah.number,
                              surahEnglishName: widget.surah.englishName,
                              surahArabicName: widget.surah.name,
                              surahTranslation: widget.surah.englishNameTranslation,
                              ayahNumber: ayah.numberInSurah,
                              juz: ayah.juz,
                              page: ayah.page,
                              ayahGlobalNumber: ayah.number,
                            );
                            context.read<QuranCubit>().updateLastRead(lastRead);
                          },
                        ),
                      );
                    },
                  ),
                ),

                // Bottom Page Swiping Controls Bar
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary),
                        onPressed: _currentPageIndex > 0
                            ? () {
                                _pageController.animateToPage(
                                  _currentPageIndex - 1,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainer,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.secondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          'Page ${_currentPageIndex + 1} of ${pages.length}',
                          style: AppTypography.labelLg.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary),
                        onPressed: _currentPageIndex < pages.length - 1
                            ? () {
                                _pageController.animateToPage(
                                  _currentPageIndex + 1,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            );
          }

          if (state is QuranErrorState) {
            return Center(child: Text(state.message));
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
