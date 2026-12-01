import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';

/// Filter chips for Central/State level and Scheme Category, plus Sort selector.
class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  static const List<Map<String, String>> _categories = [
    {'value': 'Education', 'key': 'cat_filter_education'},
    {'value': 'Health', 'key': 'cat_filter_health'},
    {'value': 'Agriculture', 'key': 'cat_filter_agriculture'},
    {'value': 'Business', 'key': 'cat_filter_business'},
    {'value': 'Women', 'key': 'cat_filter_women'},
    {'value': 'Housing', 'key': 'cat_filter_housing'},
    {'value': 'Pension', 'key': 'cat_filter_pension'},
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilterChip(
              label: Text(provider.tr('filter_central')),
              selected: provider.selectedLevel == 'Central',
              onSelected: (_) => provider.setLevelFilter('Central'),
              materialTapTargetSize: MaterialTapTargetSize.padded,
            ),
            FilterChip(
              label: Text(provider.tr('filter_state')),
              selected: provider.selectedLevel == 'State',
              onSelected: (_) => provider.setLevelFilter('State'),
              materialTapTargetSize: MaterialTapTargetSize.padded,
            ),
            const SizedBox(width: 8),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  provider.tr('sort_label'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<SortOption>(
                  value: provider.sortOption,
                  underline: const SizedBox.shrink(),
                  borderRadius: BorderRadius.circular(12),
                  items: [
                    DropdownMenuItem(
                      value: SortOption.bestMatch,
                      child: Text(provider.tr('sort_best_match')),
                    ),
                    DropdownMenuItem(
                      value: SortOption.nearestDeadline,
                      child: Text(provider.tr('sort_nearest_deadline')),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) provider.setSortOption(val);
                  },
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories.map((cat) {
              final value = cat['value']!;
              final label = provider.tr(cat['key']!);
              final selected = provider.selectedCategory == value;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (_) => provider.setCategoryFilter(value),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}