import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../cubit/quran_cubit.dart';
import '../cubit/quran_state.dart';
import '../widgets/surah_item_card.dart';
import 'surah_detail_screen.dart';

class SavedSurahsScreen extends StatefulWidget {
  const SavedSurahsScreen({super.key});

  @override
  State<SavedSurahsScreen> createState() => _SavedSurahsScreenState();
}

class _SavedSurahsScreenState extends State<SavedSurahsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<QuranCubit>().loadHomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
      ),
      body: BlocBuilder<QuranCubit, QuranState>(
        builder: (context, state) {
          if (state is! QuranLoadedState) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            );
          }

          final favoriteSurahs = state.allSurahs
              .where((s) => state.favoriteSurahNumbers.contains(s.number))
              .toList();

          if (favoriteSurahs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_rounded,
                    size: 64,
                    color: AppColors.primary.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No Favorite Surahs Yet',
                    style: AppTypography.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap the bookmark icon on any Surah to save it here.',
                    style: AppTypography.bodySm,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 12),
            itemCount: favoriteSurahs.length,
            itemBuilder: (context, index) {
              final surah = favoriteSurahs[index];
              return SurahItemCard(
                surah: surah,
                isFavorite: true,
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
                      content: Text('Removed ${surah.englishName} from favorites'),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
