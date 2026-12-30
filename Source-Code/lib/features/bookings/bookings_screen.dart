import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import 'models/booking.dart';
import 'models/booking_category.dart';
import 'widgets/booking_category_chip.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({
    super.key,
    required this.bookings,
    required this.onAddBooking,
  });

  final List<Booking> bookings;
  final VoidCallback onAddBooking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings'),
        actions: [
          IconButton(
            onPressed: onAddBooking,
            tooltip: 'Add booking',
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
        children: [
          if (bookings.isEmpty)
            Center(
              child: Column(
                children: [
                  Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: AppTheme.purple.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Icon(
                      Icons.event_note_rounded,
                      color: AppTheme.purple,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No bookings yet',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your client bookings will appear here.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppTheme.navy.withValues(alpha: 0.68),
                    ),
                  ),
                ],
              ),
            ),
          if (bookings.isNotEmpty)
            ...bookings.map(
              (booking) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: booking.category.pastelColor,
                    child: Icon(
                      booking.category.icon,
                      color: booking.category.foregroundColor,
                    ),
                  ),
                  title: Text(booking.clientName),
                  subtitle: Text(
                    '${booking.category.label} | '
                    '${booking.eventDate.toIso8601String().substring(0, 10)}',
                  ),
                  trailing: Text(booking.totalPrice.toStringAsFixed(2)),
                ),
              ),
            ),
          const SizedBox(height: 32),
          Text(
            'Event categories',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: BookingCategory.values
                .map((category) => BookingCategoryChip(category: category))
                .toList(),
          ),
        ],
      ),
    );
  }
}
