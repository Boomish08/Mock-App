import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import '../../core/widgets/notifyloop_logo.dart';
import '../bookings/models/booking.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.bookings,
    required this.onAddBooking,
    required this.onOpenBookings,
    required this.onOpenCalendar,
  });

  final List<Booking> bookings;
  final VoidCallback onAddBooking;
  final VoidCallback onOpenBookings;
  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final upcomingCount = bookings
        .where(
          (booking) => !DateUtils.dateOnly(booking.eventDate).isBefore(today),
        )
        .length;
    final upcomingBookings =
        bookings
            .where(
              (booking) =>
                  !DateUtils.dateOnly(booking.eventDate).isBefore(today),
            )
            .toList()
          ..sort((a, b) => a.eventDate.compareTo(b.eventDate));
    final paymentDeadlines =
        bookings.where((booking) => booking.balanceDue > 0).toList()
          ..sort((a, b) => a.paymentDueDate.compareTo(b.paymentDueDate));
    final outstanding = bookings.fold<double>(
      0,
      (sum, booking) => sum + booking.balanceDue,
    );
    final collected = bookings.fold<double>(
      0,
      (sum, booking) => sum + booking.advancePaid,
    );
    final metrics = [
      _DashboardMetric(
        label: 'Total bookings',
        value: bookings.length.toString(),
        icon: Icons.event_note_rounded,
      ),
      _DashboardMetric(
        label: 'Upcoming events',
        value: upcomingCount.toString(),
        icon: Icons.calendar_month_rounded,
      ),
      _DashboardMetric(
        label: 'Outstanding',
        value: outstanding.toStringAsFixed(2),
        icon: Icons.payments_rounded,
      ),
      _DashboardMetric(
        label: 'Collected',
        value: collected.toStringAsFixed(2),
        icon: Icons.account_balance_wallet_rounded,
      ),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          const NotifyloopLogo(),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.navy, AppTheme.purple],
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x2A6247F5),
                  blurRadius: 28,
                  offset: Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OVERVIEW',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.74),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your business at a glance',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    height: 1.18,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Bookings and payments, all in one place.',
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: Colors.white.withValues(alpha: 0.78)),
                ),
                const SizedBox(height: 22),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: metrics.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.1,
                  ),
                  itemBuilder: (context, index) =>
                      _MetricCard(metric: metrics[index]),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Upcoming events',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.navy,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextButton(
                onPressed: onOpenBookings,
                child: const Text('See all'),
              ),
            ],
          ),
          if (upcomingBookings.isEmpty)
            const _DashboardEmptyCard(
              icon: Icons.celebration_outlined,
              title: 'No upcoming events',
              message: 'Your booked events will appear here.',
            ),
          if (upcomingBookings.isNotEmpty)
            ...upcomingBookings
                .take(3)
                .map((booking) => _UpcomingEventCard(booking: booking)),
          const SizedBox(height: 24),
          Text(
            'Payment deadlines',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (paymentDeadlines.isEmpty)
            const _DashboardEmptyCard(
              icon: Icons.payments_outlined,
              title: 'No payments due',
              message: 'Upcoming payment deadlines will show up here.',
            ),
          if (paymentDeadlines.isNotEmpty)
            ...paymentDeadlines
                .take(3)
                .map((booking) => _PaymentDeadlineCard(booking: booking)),
          const SizedBox(height: 24),
          Text(
            'Quick actions',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onAddBooking,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add booking'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onOpenCalendar,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: const Text('Calendar'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DashboardMetric {
  const _DashboardMetric({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.metric});

  final _DashboardMetric metric;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            metric.icon,
            color: Colors.white.withValues(alpha: 0.9),
            size: 21,
          ),
          const Spacer(),
          Text(
            metric.label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.78),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            metric.value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardEmptyCard extends StatelessWidget {
  const _DashboardEmptyCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.purple.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: AppTheme.purple),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppTheme.navy,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.navy.withValues(alpha: 0.68),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UpcomingEventCard extends StatelessWidget {
  const _UpcomingEventCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Card(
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
          '${booking.category.label} | ${_formatDate(booking.eventDate)}',
        ),
      ),
    );
  }
}

class _PaymentDeadlineCard extends StatelessWidget {
  const _PaymentDeadlineCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.pink.withValues(alpha: 0.14),
          child: const Icon(Icons.payments_outlined, color: AppTheme.pink),
        ),
        title: Text(booking.clientName),
        subtitle: Text('Due ${_formatDate(booking.paymentDueDate)}'),
        trailing: Text(booking.balanceDue.toStringAsFixed(2)),
      ),
    );
  }
}

String _formatDate(DateTime date) => date.toIso8601String().substring(0, 10);
