import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import 'models/booking.dart';
import 'models/booking_category.dart';
import 'widgets/booking_category_chip.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({
    super.key,
    required this.bookings,
    required this.onAddBooking,
    required this.onOpenBooking,
  });

  final List<Booking> bookings;
  final VoidCallback onAddBooking;
  final ValueChanged<Booking> onOpenBooking;

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final filteredBookings = widget.bookings.where((booking) {
      return booking.clientName.toLowerCase().contains(query) ||
          booking.category.label.toLowerCase().contains(query) ||
          _formatDate(booking.eventDate).contains(query);
    }).toList()..sort((a, b) => a.eventDate.compareTo(b.eventDate));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookings'),
        actions: [
          IconButton(
            onPressed: widget.onAddBooking,
            tooltip: 'Add booking',
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          TextField(
            key: const ValueKey('booking-search-field'),
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search bookings',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(
                  color: AppTheme.purple,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          if (widget.bookings.isEmpty) ...[
            const _BookingsEmptyState(
              title: 'No bookings yet',
              message: 'Your client bookings will appear here.',
              icon: Icons.event_note_rounded,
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
          ] else if (filteredBookings.isEmpty) ...[
            const _BookingsEmptyState(
              title: 'No matching bookings',
              message: 'Try another client name, date, or category.',
              icon: Icons.search_off_rounded,
            ),
          ] else ...[
            for (final booking in filteredBookings)
              _BookingListCard(
                booking: booking,
                onTap: () => widget.onOpenBooking(booking),
              ),
          ],
        ],
      ),
    );
  }
}

class _BookingListCard extends StatelessWidget {
  const _BookingListCard({required this.booking, required this.onTap});

  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: booking.category.pastelColor,
                child: Icon(
                  booking.category.icon,
                  color: booking.category.foregroundColor,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      booking.clientName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: AppTheme.navy,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      booking.category.label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.navy.withValues(alpha: 0.68),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDate(booking.eventDate),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.navy.withValues(alpha: 0.68),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    booking.totalPrice.toStringAsFixed(2),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _PaymentStatusBadge(status: booking.paymentStatus),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentStatusBadge extends StatelessWidget {
  const _PaymentStatusBadge({required this.status});

  final BookingPaymentStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppTheme.navy.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _BookingsEmptyState extends StatelessWidget {
  const _BookingsEmptyState({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppTheme.purple.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Icon(icon, color: AppTheme.purple, size: 40),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppTheme.navy.withValues(alpha: 0.68)),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}
