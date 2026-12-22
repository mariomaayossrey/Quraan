import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../cubit/quran_state.dart';

class SurahFilterChips extends StatelessWidget {
  final SurahFilter selectedFilter;
  final ValueChanged<SurahFilter> onFilterChanged;

  const SurahFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          _buildChip(
            label: 'All Surahs',
            filter: SurahFilter.all,
          ),
          const SizedBox(width: 8),
          _buildChip(
            label: 'Meccan',
            filter: SurahFilter.meccan,
          ),
          const SizedBox(width: 8),
          _buildChip(
            label: 'Medinan',
            filter: SurahFilter.medinan,
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainer,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.filter_list_rounded,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip({required String label, required SurahFilter filter}) {
    final isSelected = selectedFilter == filter;
    return GestureDetector(
      onTap: () => onFilterChanged(filter),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceContainer,
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? null
              : Border.all(color: AppColors.outlineVariant.withOpacity(0.3)),
        ),
        child: Text(
          label,
          style: AppTypography.bodySm.copyWith(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
