import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notifyloop/core/app.dart';
import 'package:notifyloop/core/app_theme.dart';
import 'package:notifyloop/core/widgets/notifyloop_logo.dart';
import 'package:notifyloop/features/bookings/models/booking_category.dart';
import 'package:notifyloop/features/bookings/booking_form_screen.dart';
import 'package:notifyloop/features/dashboard/dashboard_screen.dart';

void main() {
  test('Booking categories have distinct icons and pastel colors', () {
    expect(BookingCategory.values.map((category) => category.label), [
      'Wedding',
      'Birthday',
      'Corporate',
      'Party',
      'Other Services',
    ]);
    expect(
      BookingCategory.values.map((category) => category.icon).toSet(),
      hasLength(BookingCategory.values.length),
    );
    expect(
      BookingCategory.values.map((category) => category.pastelColor).toSet(),
      hasLength(BookingCategory.values.length),
    );
  });

  testWidgets('Onboarding leads to the four-tab app shell', (tester) async {
    await _showOnboarding(tester);
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(app.title, 'Notifyloop');
    expect(app.theme?.useMaterial3, isTrue);
    expect(app.theme?.colorScheme.primary, AppTheme.purple);
    expect(app.theme?.colorScheme.onSurface, AppTheme.navy);
    expect(app.theme?.textTheme.bodyMedium?.fontFamily, 'Plus Jakarta Sans');
    expect(app.theme?.textTheme.bodyMedium?.color, AppTheme.navy);
    expect(app.theme?.cardTheme.color, Colors.white);
    expect(app.theme?.cardTheme.elevation, greaterThan(0));
    expect(app.theme?.cardTheme.shape, isA<RoundedRectangleBorder>());
    expect(find.byType(NotifyloopLogo), findsNothing);
    expect(
      find.text('Every booking, beautifully in one place.'),
      findsOneWidget,
    );
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text("Know what's paid and what's due."), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(
      find.text('Never miss a celebration or a due date.'),
      findsOneWidget,
    );
    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
      findsOneWidget,
    );
    for (final destination in ['Bookings', 'Calendar', 'Settings']) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(destination),
        ),
        findsOneWidget,
      );
    }
    expect(find.text('Total bookings'), findsOneWidget);
    expect(find.text('Outstanding'), findsOneWidget);
    expect(find.text('Collected'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
    expect(find.text('0.00'), findsNWidgets(2));
    expect(find.text('Upcoming events'), findsOneWidget);
    final homeScroll = _dashboardScroll();
    await tester.scrollUntilVisible(
      find.text('No upcoming events'),
      250,
      scrollable: homeScroll,
    );
    expect(find.text('No upcoming events'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Payment deadlines'),
      250,
      scrollable: homeScroll,
    );
    expect(find.text('No payments due'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        'notifyloop_onboarding_complete',
      ),
      isTrue,
    );

    final addBookingShortcut = find.widgetWithText(FilledButton, 'Add booking');
    await tester.scrollUntilVisible(
      addBookingShortcut,
      250,
      scrollable: homeScroll,
    );
    await tester.tap(addBookingShortcut);
    await tester.pumpAndSettle();
    final bookingFormScroll = _bookingFormScroll();
    await tester.scrollUntilVisible(
      find.text('Save booking'),
      250,
      scrollable: bookingFormScroll,
    );
    expect(find.text('Save booking'), findsOneWidget);
    expect(find.byKey(const ValueKey('booking-client-name')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(_navigationLabel('Home'));
    await tester.pumpAndSettle();
    final calendarShortcut = find.widgetWithText(OutlinedButton, 'Calendar');
    await tester.scrollUntilVisible(
      calendarShortcut,
      250,
      scrollable: _dashboardScroll(),
    );
    await tester.tap(calendarShortcut);
    await tester.pumpAndSettle();
    expect(find.text('Your calendar is clear'), findsOneWidget);

    await tester.tap(_navigationLabel('Home'));
    await tester.pumpAndSettle();
    await tester.tap(_navigationLabel('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('No bookings yet'), findsOneWidget);
    for (final category in BookingCategory.values) {
      expect(find.text(category.label), findsOneWidget);
    }

    await tester.tap(_navigationLabel('Calendar'));
    await tester.pumpAndSettle();
    expect(find.text('Your calendar is clear'), findsOneWidget);

    await tester.tap(_navigationLabel('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('More tools'), findsOneWidget);

    await tester.tap(find.text('Calculator'));
    await tester.pumpAndSettle();
    expect(find.text('Rainwater calculator'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('No saved calculations'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();
    expect(find.text('Harvesting tips'), findsOneWidget);
  });

  testWidgets('Skip saves onboarding completion for future launches', (
    tester,
  ) async {
    await _showOnboarding(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.pumpWidget(const NotifyloopApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Every booking, beautifully in one place.'), findsNothing);
  });

  testWidgets('Booking form validates and updates dashboard totals', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await _showOnboarding(tester);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    final addBookingShortcut = find.widgetWithText(FilledButton, 'Add booking');
    await tester.scrollUntilVisible(
      addBookingShortcut,
      250,
      scrollable: _dashboardScroll(),
    );
    await tester.tap(addBookingShortcut);
    await tester.pumpAndSettle();

    final bookingFormScroll = _bookingFormScroll();
    await tester.scrollUntilVisible(
      find.text('Save booking'),
      250,
      scrollable: bookingFormScroll,
    );
    await tester.ensureVisible(find.text('Save booking'));
    await tester.tap(find.text('Save booking'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required'), findsOneWidget);
    expect(find.text('Choose an event category'), findsOneWidget);
    expect(find.text('Enter a date'), findsNWidgets(2));
    expect(find.text('Enter a total greater than 0'), findsOneWidget);

    await _enterBookingField(tester, 'booking-client-name', 'Avery Chen');
    final eventDate = await _chooseBookingDate(tester, 'booking-event-date');
    await _enterBookingField(tester, 'booking-total-price', '1200');
    await _enterBookingField(tester, 'booking-advance-paid', '1300');
    await _enterBookingField(
      tester,
      'booking-notes',
      'Ceremony at the garden.',
    );
    final paymentDueDate = await _chooseBookingDate(
      tester,
      'booking-payment-due-date',
    );
    await tester.drag(_bookingFormScroll(), const Offset(0, 320));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Wedding'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Save booking'),
      250,
      scrollable: bookingFormScroll,
    );
    await tester.ensureVisible(find.text('Save booking'));
    await tester.tap(find.text('Save booking'));
    await tester.pumpAndSettle();
    expect(find.text('Advance cannot exceed the total price'), findsOneWidget);

    await _enterBookingField(tester, 'booking-advance-paid', '300');
    await tester.scrollUntilVisible(
      find.text('Save booking'),
      250,
      scrollable: bookingFormScroll,
    );
    await tester.ensureVisible(find.text('Save booking'));
    await tester.tap(find.text('Save booking'));
    await tester.pumpAndSettle();

    final homeScroll = find
        .descendant(
          of: find.byType(DashboardScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.drag(homeScroll, const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(find.text('1'), findsNWidgets(2));
    expect(find.text('900.00'), findsOneWidget);
    expect(find.text('300.00'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Avery Chen'),
      250,
      scrollable: homeScroll,
    );
    expect(find.text('Avery Chen'), findsOneWidget);
    expect(find.text('Wedding | $eventDate'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Due $paymentDueDate'),
      250,
      scrollable: homeScroll,
    );
    expect(find.text('Due $paymentDueDate'), findsOneWidget);

    await tester.tap(_navigationLabel('Bookings'));
    await tester.pumpAndSettle();
    expect(find.text('Avery Chen'), findsOneWidget);
    expect(find.text('1200.00'), findsOneWidget);
    expect(find.text('Partially paid'), findsOneWidget);

    final searchField = find.byKey(const ValueKey('booking-search-field'));
    await tester.enterText(searchField, 'no matching client');
    await tester.pumpAndSettle();
    expect(find.text('No matching bookings'), findsOneWidget);
    expect(find.text('Avery Chen'), findsNothing);

    await tester.enterText(searchField, 'wedding');
    await tester.pumpAndSettle();
    expect(find.text('Avery Chen'), findsOneWidget);
    expect(find.text('Partially paid'), findsOneWidget);

    await tester.tap(find.text('Avery Chen'));
    await tester.pumpAndSettle();
    expect(find.text('Booking details'), findsOneWidget);
    expect(find.text('Payment summary'), findsOneWidget);
    expect(find.text('900.00'), findsOneWidget);
    expect(find.text('Ceremony at the garden.'), findsOneWidget);

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit booking'), findsOneWidget);
    await _enterBookingField(
      tester,
      'booking-client-name',
      'Avery Chen Updated',
    );
    await _enterBookingField(
      tester,
      'booking-notes',
      'Updated ceremony notes.',
    );
    final editFormScroll = _bookingFormScroll();
    await tester.scrollUntilVisible(
      find.text('Save changes'),
      250,
      scrollable: editFormScroll,
    );
    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Avery Chen Updated'), findsOneWidget);
    expect(find.text('Updated ceremony notes.'), findsOneWidget);

    await tester.ensureVisible(find.text('Delete'));
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    final confirmDelete = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.text('Delete'),
    );
    await tester.tap(confirmDelete);
    await tester.pumpAndSettle();
    expect(find.text('No bookings yet'), findsOneWidget);
  });
}

Future<void> _showOnboarding(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(const NotifyloopApp());
  expect(find.byType(NotifyloopLogo), findsOneWidget);
  expect(find.text('Bookings, payments & reminders'), findsOneWidget);
  await tester.pumpAndSettle();
}

Future<void> _enterBookingField(
  WidgetTester tester,
  String key,
  String value,
) async {
  final field = find.byKey(ValueKey(key));
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
}

Future<String> _chooseBookingDate(WidgetTester tester, String key) async {
  final field = find.byKey(ValueKey(key));
  await tester.ensureVisible(field);
  await tester.tap(field);
  await tester.pumpAndSettle();
  expect(find.byType(DatePickerDialog), findsOneWidget);
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
  return tester.widget<TextFormField>(field).controller!.text;
}

Finder _dashboardScroll() => find
    .descendant(
      of: find.byType(DashboardScreen),
      matching: find.byType(Scrollable),
    )
    .first;

Finder _bookingFormScroll() => find
    .descendant(
      of: find.byType(BookingFormScreen),
      matching: find.byType(Scrollable),
    )
    .first;

Finder _navigationLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));
