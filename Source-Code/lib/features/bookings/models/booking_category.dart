import 'package:material_ui/material_ui.dart';

enum BookingCategory {
  wedding(
    'Wedding',
    Icons.favorite_rounded,
    Color(0xFFFCE4EC),
    Color(0xFFAD315D),
  ),
  birthday(
    'Birthday',
    Icons.cake_rounded,
    Color(0xFFFFF1D9),
    Color(0xFF99620A),
  ),
  corporate(
    'Corporate',
    Icons.business_center_rounded,
    Color(0xFFE4F1FC),
    Color(0xFF356B9B),
  ),
  party(
    'Party',
    Icons.celebration_rounded,
    Color(0xFFF0E8FF),
    Color(0xFF6842A8),
  ),
  otherServices(
    'Other Services',
    Icons.auto_awesome_rounded,
    Color(0xFFE4F4EC),
    Color(0xFF39795B),
  );

  const BookingCategory(
    this.label,
    this.icon,
    this.pastelColor,
    this.foregroundColor,
  );

  final String label;
  final IconData icon;
  final Color pastelColor;
  final Color foregroundColor;
}
