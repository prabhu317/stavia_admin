import 'package:flutter/material.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';

class FilterOption {
  const FilterOption(this.value, this.label);

  final String value;
  final String label;
}

class FilterChips extends StatelessWidget {
  const FilterChips({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<FilterOption> options;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in options) ...[
            ChoiceChip(
              label: Text(option.label),
              selected: option.value == selected,
              onSelected: (_) => onSelected(option.value),
              selectedColor: AppColors.forest100,
              showCheckmark: false,
              side: const BorderSide(color: AppColors.zinc200),
              backgroundColor: Colors.white,
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
