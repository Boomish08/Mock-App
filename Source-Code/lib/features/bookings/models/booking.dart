import 'booking_category.dart';

enum BookingPaymentStatus {
  paid('Paid'),
  partiallyPaid('Partially paid'),
  unpaid('Unpaid'),
  overdue('Overdue');

  const BookingPaymentStatus(this.label);

  final String label;
}

class Booking {
  const Booking({
    required this.id,
    required this.clientName,
    required this.eventDate,
    required this.category,
    required this.totalPrice,
    required this.advancePaid,
    required this.paymentDueDate,
    required this.notes,
  });

  final String id;
  final String clientName;
  final DateTime eventDate;
  final BookingCategory category;
  final double totalPrice;
  final double advancePaid;
  final DateTime paymentDueDate;
  final String notes;

  double get balanceDue => totalPrice - advancePaid;

  BookingPaymentStatus get paymentStatus {
    if (balanceDue <= 0) return BookingPaymentStatus.paid;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDate = DateTime(
      paymentDueDate.year,
      paymentDueDate.month,
      paymentDueDate.day,
    );
    if (dueDate.isBefore(today)) return BookingPaymentStatus.overdue;
    if (advancePaid > 0) return BookingPaymentStatus.partiallyPaid;
    return BookingPaymentStatus.unpaid;
  }
}
