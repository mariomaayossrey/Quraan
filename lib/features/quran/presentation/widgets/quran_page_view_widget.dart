import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/arabic_utils.dart';
import '../../../../core/services/quran_audio_service.dart';
import '../../domain/entities/ayah.dart';

class QuranPageViewWidget extends StatefulWidget {
  final List<Ayah> ayahs;
  final String? surahName;
  final String? surahTranslation;
  final int? surahNumber;
  final Function(Ayah)? onAyahTap;

  const QuranPageViewWidget({
    super.key,
    required this.ayahs,
    this.surahName,
    this.surahTranslation,
    this.surahNumber,
    this.onAyahTap,
  });

  @override
  State<QuranPageViewWidget> createState() => _QuranPageViewWidgetState();
}

class _QuranPageViewWidgetState extends State<QuranPageViewWidget> {
  int? _selectedAyahNumber;

  @override
  Widget build(BuildContext context) {
    if (widget.ayahs.isEmpty) return const SizedBox.shrink();

    final firstAyah = widget.ayahs.first;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.secondaryContainer,
          width: 2.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Quran Page Top Decorative Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer.withValues(alpha: 0.7),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(22),
                topRight: Radius.circular(22),
              ),
              border: Border(
                bottom: BorderSide(
                  color: AppColors.outlineVariant.withValues(alpha: 0.4),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.surahName != null
                      ? 'Surah ${widget.surahName}'
                      : 'Juz ${firstAyah.juz}',
                  style: AppTypography.bodySm.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Page ${firstAyah.page}',
                    style: AppTypography.bodySm.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Continuous Side-by-Side Inline Quran Page Text
          Padding(
            padding: const EdgeInsets.all(22),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: RichText(
                textAlign: TextAlign.justify,
                text: TextSpan(
                  children: widget.ayahs.expand((ayah) {
                    final isSelected = _selectedAyahNumber == ayah.numberInSurah;
                    final cleanedText = ArabicUtils.cleanAyahText(ayah.text);
                    final endSymbol = ArabicUtils.getAyahEndSymbol(ayah.numberInSurah);

                    return [
                      // Inline Clean Verse Text (flows continuously side-by-side)
                      TextSpan(
                        text: '$cleanedText ',
                        style: AppTypography.arabicLg.copyWith(
                          fontSize: 23,
                          height: 2.3,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                          backgroundColor: isSelected
                              ? AppColors.secondaryContainer.withValues(alpha: 0.4)
                              : Colors.transparent,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            setState(() {
                              _selectedAyahNumber = ayah.numberInSurah;
                            });
                            if (widget.onAyahTap != null) {
                              widget.onAyahTap!(ayah);
                            } else {
                              _showAyahBottomSheet(context, ayah);
                            }
                          },
                      ),
                      // Inline Verse Symbol
                      TextSpan(
                        text: endSymbol,
                        style: AppTypography.arabicLg.copyWith(
                          fontSize: 19,
                          color: AppColors.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            setState(() {
                              _selectedAyahNumber = ayah.numberInSurah;
                            });
                            _showAyahBottomSheet(context, ayah);
                          },
                      ),
                    ];
                  }).toList(),
                ),
              ),
            ),
          ),

          // Page Footer Divider
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer.withValues(alpha: 0.4),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(22),
                bottomRight: Radius.circular(22),
              ),
            ),
            child: Center(
              child: Text(
                '❖ ❖ ❖',
                style: TextStyle(
                  color: AppColors.secondary.withValues(alpha: 0.7),
                  fontSize: 12,
                  letterSpacing: 4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAyahBottomSheet(BuildContext context, Ayah ayah) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: AppColors.surface,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Ayah ${ayah.numberInSurah} • Page ${ayah.page} • Juz ${ayah.juz}',
                    style: AppTypography.titleMedium.copyWith(fontSize: 16),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  ArabicUtils.cleanAyahText(ayah.text),
                  style: AppTypography.arabicLg.copyWith(
                    fontSize: 22,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      QuranAudioService.instance.playAyah(ayah);
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Play'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: ArabicUtils.cleanAyahText(ayah.text)));
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Ayah text copied!')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Copy'),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
