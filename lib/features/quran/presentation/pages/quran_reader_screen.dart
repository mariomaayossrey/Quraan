import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../cubit/quran_cubit.dart';
import '../cubit/quran_state.dart';
import '../widgets/quran_page_view_widget.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/entities/last_read.dart';

class QuranReaderScreen extends StatefulWidget {
  final int initialPage;

  const QuranReaderScreen({super.key, this.initialPage = 1});

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  late PageController _pageController;
  late int _currentPage;
  List<Ayah> _currentAyahs = [];

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _pageController = PageController(initialPage: _currentPage - 1);
    context.read<QuranCubit>().loadPage(_currentPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int pageNum) {
    if (pageNum >= 1 && pageNum <= 604) {
      _pageController.animateToPage(
        pageNum - 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _saveLastRead({Ayah? ayah}) {
    final target = ayah ??
        (_currentAyahs.isNotEmpty ? _currentAyahs.last : null);
    if (target == null || target.surahNumber == 0) return;

    context.read<QuranCubit>().updateLastRead(
          LastRead(
            surahNumber: target.surahNumber,
            surahEnglishName: target.surahEnglishName,
            surahArabicName: target.surahName,
            surahTranslation: target.surahEnglishNameTranslation,
            ayahNumber: target.numberInSurah,
            juz: target.juz,
            page: target.page,
            ayahGlobalNumber: target.number,
          ),
        );
  }

  void _onSaveAndContinue() {
    _saveLastRead();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.primary,
        content: Text('Reading position saved! Resume anytime from Home.'),
      ),
    );
  }

  void _showJumpToPageDialog() {
    final textController = TextEditingController(text: '$_currentPage');
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Jump to Page', style: AppTypography.titleMedium),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Enter page number (1 - 604):', style: AppTypography.bodySm),
              const SizedBox(height: 12),
              TextField(
                controller: textController,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  hintText: 'e.g. 1, 562, 604',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                final page = int.tryParse(textController.text.trim());
                if (page != null && page >= 1 && page <= 604) {
                  Navigator.pop(context);
                  _goToPage(page);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid page (1 - 604)')),
                  );
                }
              },
              child: const Text('Go'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Quran Reader • Page $_currentPage / 604',
          style: AppTypography.titleMedium,
        ),
        actions: [
          IconButton(
            tooltip: 'Jump to Page',
            icon: const Icon(Icons.import_contacts_rounded, color: AppColors.primary),
            onPressed: _showJumpToPageDialog,
          ),
          IconButton(
            tooltip: 'Save & Continue',
            icon: const Icon(Icons.bookmark_added_rounded, color: AppColors.primary),
            onPressed: _onSaveAndContinue,
          ),
        ],
      ),
      body: BlocListener<QuranCubit, QuranState>(
        listener: (context, state) {
          if (state is QuranPageLoadedState &&
              state.pageNumber == _currentPage) {
            _currentAyahs = state.ayahs;
          }
        },
        child: Column(
        children: [
          // Main Swipable PageView (Pages 1 to 604)
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: 604,
              onPageChanged: (pageIndex) {
                final pageNum = pageIndex + 1;
                setState(() {
                  _currentPage = pageNum;
                });
                context.read<QuranCubit>().loadPage(pageNum);
              },
              itemBuilder: (context, pageIndex) {
                return BlocBuilder<QuranCubit, QuranState>(
                  builder: (context, state) {
                    if (state is QuranPageLoadingState) {
                      return const Center(
                        child: CircularProgressIndicator(color: AppColors.primary),
                      );
                    }

                    if (state is QuranPageLoadedState && state.pageNumber == pageIndex + 1) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: QuranPageViewWidget(
                          ayahs: state.ayahs,
                          onAyahTap: (ayah) => _saveLastRead(ayah: ayah),
                        ),
                      );
                    }

                    return const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    );
                  },
                );
              },
            ),
          ),

          // Bottom Swiping Navigation Controls Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                // Previous Page Button
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.primary),
                  onPressed: _currentPage > 1
                      ? () => _goToPage(_currentPage - 1)
                      : null,
                ),

                // Jump to Page Chip Indicator
                Expanded(
                  child: Center(
                    child: GestureDetector(
                  onTap: _showJumpToPageDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.secondary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Page $_currentPage of 604',
                          style: AppTypography.labelLg.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_drop_down_rounded,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                    ),
                  ),
                ),

                // Save & Continue Button
                TextButton.icon(
                  onPressed: _onSaveAndContinue,
                  icon: const Icon(
                    Icons.bookmark_added_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    'Save & Continue',
                    style: AppTypography.labelLg.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),

                // Next Page Button
                IconButton(
                  icon: const Icon(Icons.arrow_forward_ios_rounded, color: AppColors.primary),
                  onPressed: _currentPage < 604
                      ? () => _goToPage(_currentPage + 1)
                      : null,
                ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}
