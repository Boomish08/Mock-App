import 'booking_category.dart';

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
}
