import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/services/quran_audio_service.dart';
import '../../domain/entities/last_read.dart';
import '../cubit/quran_cubit.dart';
import '../cubit/quran_state.dart';
import '../widgets/header_widget.dart';
import '../widgets/last_read_card.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/surah_filter_chips.dart';
import '../widgets/surah_item_card.dart';
import 'surah_detail_screen.dart';
import 'quran_reader_screen.dart';

class HomeSurahsScreen extends StatefulWidget {
  const HomeSurahsScreen({super.key});

  @override
  State<HomeSurahsScreen> createState() => _HomeSurahsScreenState();
}

class _HomeSurahsScreenState extends State<HomeSurahsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<QuranCubit>().loadHomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocConsumer<QuranCubit, QuranState>(
          listener: (context, state) {
            if (state is QuranErrorState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            if (state is QuranLoadingState) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }

            if (state is QuranLoadedState) {
              return CustomScrollView(
                slivers: [
                  const SliverToBoxAdapter(child: HeaderWidget()),
                  SliverToBoxAdapter(
                    child: SearchBarWidget(
                      onChanged: (query) {
                        context.read<QuranCubit>().filterSurahs(query: query);
                      },
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: LastReadCard(
                      lastRead: state.lastRead,
                      onResumePressed: () {
                        final lr = state.lastRead ??
                            const LastRead(
                              surahNumber: 67,
                              surahEnglishName: 'Surah Al-Mulk',
                              surahArabicName: 'سورة الملك',
                              surahTranslation: 'The Sovereignty',
                              ayahNumber: 14,
                              juz: 29,
                              page: 562,
                            );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => QuranReaderScreen(
                              initialPage: lr.page,
                            ),
                          ),
                        );
                      },
                      onListenPressed: () {
                        final globalNumber = state.lastRead?.ayahGlobalNumber ?? 0;
                        if (globalNumber > 0) {
                          QuranAudioService.instance.playAyahNumber(globalNumber);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Save a reading position first to listen.'),
                            ),
                          );
                        }
                      },
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Surahs',
                            style: AppTypography.displayLg.copyWith(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${state.filteredSurahs.length} shown',
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: SurahFilterChips(
                      selectedFilter: state.selectedFilter,
                      onFilterChanged: (filter) {
                        context.read<QuranCubit>().filterSurahs(filter: filter);
                      },
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 8)),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final surah = state.filteredSurahs[index];
                        final isFavorite = state.favoriteSurahNumbers.contains(surah.number);
                        return SurahItemCard(
                          surah: surah,
                          isFavorite: isFavorite,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SurahDetailScreen(surah: surah),
                              ),
                            );
                          },
                          onBookmarkTap: () {
                            context.read<QuranCubit>().toggleFavoriteSurah(surah.number);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isFavorite
                                      ? 'Removed ${surah.englishName} from favorites'
                                      : 'Added ${surah.englishName} to favorites',
                                ),
                              ),
                            );
                          },
                        );
                      },
                      childCount: state.filteredSurahs.length,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 80)),
                ],
              );
            }

            return Center(
              child: ElevatedButton(
                onPressed: () => context.read<QuranCubit>().loadHomeScreen(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Retry'),
              ),
            );
          },
        ),
      ),
    );
  }
}
