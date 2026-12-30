import 'package:material_ui/material_ui.dart';

import '../models/booking_category.dart';

class BookingCategoryChip extends StatelessWidget {
  const BookingCategoryChip({
    super.key,
    required this.category,
    this.selected = false,
    this.onSelected,
  });

  final BookingCategory category;
  final bool selected;
  final ValueChanged<bool>? onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      avatar: Icon(category.icon, size: 17, color: category.foregroundColor),
      label: Text(category.label),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: false,
      backgroundColor: category.pastelColor,
      selectedColor: category.pastelColor,
      side: BorderSide(
        color: selected
            ? category.foregroundColor
            : category.foregroundColor.withValues(alpha: 0.15),
      ),
      labelStyle: TextStyle(
        color: category.foregroundColor,
        fontWeight: FontWeight.w600,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
