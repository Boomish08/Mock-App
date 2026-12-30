import 'package:material_ui/material_ui.dart';

import '../../core/app_theme.dart';
import 'models/booking.dart';
import 'models/booking_category.dart';
import 'widgets/booking_category_chip.dart';

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key, required this.onSave, this.booking});

  final ValueChanged<Booking> onSave;
  final Booking? booking;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _categoryFieldKey = GlobalKey<FormFieldState<BookingCategory>>();
  late final TextEditingController _clientNameController;
  late final TextEditingController _eventDateController;
  late final TextEditingController _totalPriceController;
  late final TextEditingController _advancePaidController;
  late final TextEditingController _paymentDueDateController;
  late final TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final booking = widget.booking;
    _clientNameController = TextEditingController(
      text: booking?.clientName ?? '',
    );
    _eventDateController = TextEditingController(
      text: booking == null ? '' : _formatDate(booking.eventDate),
    );
    _totalPriceController = TextEditingController(
      text: booking?.totalPrice.toString() ?? '',
    );
    _advancePaidController = TextEditingController(
      text: (booking?.advancePaid ?? 0).toString(),
    );
    _paymentDueDateController = TextEditingController(
      text: booking == null ? '' : _formatDate(booking.paymentDueDate),
    );
    _notesController = TextEditingController(text: booking?.notes ?? '');
  }

  @override
  void dispose() {
    _clientNameController.dispose();
    _eventDateController.dispose();
    _totalPriceController.dispose();
    _advancePaidController.dispose();
    _paymentDueDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _saveBooking() {
    if (!_formKey.currentState!.validate()) return;

    final category = _categoryFieldKey.currentState?.value;
    if (category == null) {
      throw StateError('Category validation passed without a selection.');
    }

    final booking = Booking(
      id:
          widget.booking?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      clientName: _clientNameController.text.trim(),
      eventDate: DateTime.parse(_eventDateController.text.trim()),
      category: category,
      totalPrice: double.parse(_totalPriceController.text.trim()),
      advancePaid: double.parse(_advancePaidController.text.trim()),
      paymentDueDate: DateTime.parse(_paymentDueDateController.text.trim()),
      notes: _notesController.text.trim(),
    );

    widget.onSave(booking);
    Navigator.of(context).pop(booking);
  }

  String? _requiredText(String? value) {
    if (value == null || value.trim().isEmpty) return 'This field is required';
    return null;
  }

  String? _validateDate(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter a date';
    final date = DateTime.tryParse(value.trim());
    if (date == null) {
      return 'Use the format YYYY-MM-DD';
    }
    if (date.isBefore(DateTime(1900)) || date.isAfter(DateTime(2100, 12, 31))) {
      return 'Choose a date between 1900 and 2100';
    }
    return null;
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final existingDate = DateTime.tryParse(controller.text.trim());
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: existingDate ?? today,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100, 12, 31),
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: AppTheme.purple,
              onSurface: AppTheme.navy,
            ),
          ),
          child: child!,
        );
      },
    );
    if (selectedDate == null) return;
    controller.text = _formatDate(selectedDate);
  }

  String _formatDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  String? _validateTotalPrice(String? value) {
    final amount = double.tryParse(value?.trim() ?? '');
    if (amount == null || !amount.isFinite || amount <= 0) {
      return 'Enter a total greater than 0';
    }
    return null;
  }

  String? _validateAdvancePaid(String? value) {
    final amount = double.tryParse(value?.trim() ?? '');
    if (amount == null || !amount.isFinite || amount < 0) {
      return 'Enter a valid advance amount';
    }

    final total = double.tryParse(_totalPriceController.text.trim());
    if (total != null && amount > total) {
      return 'Advance cannot exceed the total price';
    }
    return null;
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: Icon(icon, color: AppTheme.purple),
      filled: true,
      fillColor: AppTheme.background,
      border: border,
      enabledBorder: border,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppTheme.purple, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _dateField({
    required Key key,
    required TextEditingController controller,
    required String label,
    required IconData icon,
  }) {
    return TextFormField(
      key: key,
      controller: controller,
      readOnly: true,
      onTap: () => _selectDate(controller),
      decoration: _inputDecoration(
        label: label,
        icon: icon,
      ).copyWith(suffixIcon: const Icon(Icons.expand_more_rounded)),
      validator: _validateDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.booking == null ? 'Add booking' : 'Edit booking'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _sectionTitle(context, 'Client details'),
                    TextFormField(
                      key: const ValueKey('booking-client-name'),
                      controller: _clientNameController,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        label: 'Client name',
                        icon: Icons.person_outline_rounded,
                      ),
                      validator: _requiredText,
                    ),
                    _sectionTitle(context, 'Event details'),
                    _dateField(
                      key: const ValueKey('booking-event-date'),
                      controller: _eventDateController,
                      label: 'Event date',
                      icon: Icons.calendar_month_outlined,
                    ),
                    FormField<BookingCategory>(
                      key: _categoryFieldKey,
                      initialValue: widget.booking?.category,
                      validator: (value) =>
                          value == null ? 'Choose an event category' : null,
                      builder: (field) => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle(context, 'Category'),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: BookingCategory.values
                                .map(
                                  (category) => BookingCategoryChip(
                                    category: category,
                                    selected: field.value == category,
                                    onSelected: (selected) => field.didChange(
                                      selected ? category : null,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                          if (field.hasError)
                            Padding(
                              padding: const EdgeInsets.only(top: 8, left: 12),
                              child: Text(
                                field.errorText!,
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: Colors.redAccent),
                              ),
                            ),
                        ],
                      ),
                    ),
                    _sectionTitle(context, 'Payment details'),
                    TextFormField(
                      key: const ValueKey('booking-total-price'),
                      controller: _totalPriceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        label: 'Total price',
                        icon: Icons.payments_outlined,
                      ),
                      validator: _validateTotalPrice,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      key: const ValueKey('booking-advance-paid'),
                      controller: _advancePaidController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      decoration: _inputDecoration(
                        label: 'Advance paid',
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                      validator: _validateAdvancePaid,
                    ),
                    const SizedBox(height: 14),
                    _dateField(
                      key: const ValueKey('booking-payment-due-date'),
                      controller: _paymentDueDateController,
                      label: 'Payment due date',
                      icon: Icons.event_available_outlined,
                    ),
                    _sectionTitle(context, 'Notes'),
                    TextFormField(
                      key: const ValueKey('booking-notes'),
                      controller: _notesController,
                      minLines: 3,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: _inputDecoration(
                        label: 'Notes (optional)',
                        icon: Icons.notes_rounded,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: _saveBooking,
              child: Text(
                widget.booking == null ? 'Save booking' : 'Save changes',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
