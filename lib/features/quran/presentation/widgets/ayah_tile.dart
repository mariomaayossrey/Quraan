import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/arabic_utils.dart';
import '../../../../core/services/quran_audio_service.dart';
import '../../domain/entities/ayah.dart';

class AyahTile extends StatefulWidget {
  final Ayah ayah;
  final VoidCallback? onBookmarkTap;
  final bool isBookmarked;

  const AyahTile({
    super.key,
    required this.ayah,
    this.onBookmarkTap,
    this.isBookmarked = false,
  });

  @override
  State<AyahTile> createState() => _AyahTileState();
}

class _AyahTileState extends State<AyahTile> {
  final QuranAudioService _audio = QuranAudioService.instance;

  bool get _isPlaying =>
      _audio.playingAyahNumber.value == widget.ayah.number &&
      _audio.isPlaying.value;

  void _onAudioStateChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _audio.playingAyahNumber.addListener(_onAudioStateChanged);
    _audio.isPlaying.addListener(_onAudioStateChanged);
  }

  @override
  void dispose() {
    _audio.playingAyahNumber.removeListener(_onAudioStateChanged);
    _audio.isPlaying.removeListener(_onAudioStateChanged);
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    await _audio.playAyah(widget.ayah);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ayahEndSymbol = ArabicUtils.getAyahEndSymbol(widget.ayah.numberInSurah);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.isBookmarked
              ? AppColors.primary
              : AppColors.cardBorder,
          width: widget.isBookmarked ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Ayah Top Action Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer.withValues(alpha: 0.6),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(19),
                topRight: Radius.circular(19),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Ayah & Juz Badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${widget.ayah.numberInSurah}',
                        style: AppTypography.bodySm.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Juz ${widget.ayah.juz}',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),

                // Action Buttons
                Row(
                  children: [
                    // Play Audio
                    IconButton(
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                      icon: Icon(
                        _isPlaying
                            ? Icons.pause_circle_filled_rounded
                            : Icons.play_circle_fill_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                      onPressed: _togglePlayback,
                    ),

                    // Bookmark
                    IconButton(
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                      icon: Icon(
                        widget.isBookmarked
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color: widget.isBookmarked
                            ? AppColors.primary
                            : AppColors.outline,
                        size: 22,
                      ),
                      onPressed: widget.onBookmarkTap,
                    ),

                    // Copy
                    IconButton(
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                      icon: const Icon(
                        Icons.copy_rounded,
                        color: AppColors.outline,
                        size: 20,
                      ),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: widget.ayah.text));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            duration: Duration(seconds: 1),
                            content: Text('Ayah text copied to clipboard!'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Ayah Arabic Text
          Padding(
            padding: const EdgeInsets.only(
              left: 20,
              right: 20,
              top: 18,
              bottom: 20,
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: RichText(
                textAlign: TextAlign.justify,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: widget.ayah.text,
                      style: AppTypography.arabicLg.copyWith(
                        fontSize: 24,
                        height: 2.2,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextSpan(
                      text: ayahEndSymbol,
                      style: AppTypography.arabicLg.copyWith(
                        fontSize: 20,
                        color: AppColors.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
