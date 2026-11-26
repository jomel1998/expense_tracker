import 'package:flutter/material.dart';
import 'package:flutter_application_2/core/constants/app_categories.dart';

/// Horizontal wrap of selectable category chips with icon + color.
class CategoryPicker extends StatelessWidget {
  const CategoryPicker({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  final List<AppCategory> categories;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final c in categories)
          ChoiceChip(
            avatar: Icon(
              c.icon,
              size: 18,
              color: selectedId == c.id ? Colors.white : c.color,
            ),
            label: Text(c.name),
            selected: selectedId == c.id,
            selectedColor: c.color,
            labelStyle: TextStyle(
              color: selectedId == c.id
                  ? Colors.white
                  : Theme.of(context).colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
            onSelected: (_) => onSelected(c.id),
          ),
      ],
    );
  }
}
