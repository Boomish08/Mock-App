import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notifyloop/core/app.dart';
import 'package:notifyloop/core/app_theme.dart';
import 'package:notifyloop/core/widgets/notifyloop_logo.dart';
import 'package:notifyloop/features/bookings/models/booking_category.dart';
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
    expect(find.text('0'), findsNWidgets(4));
    expect(find.text('Upcoming events'), findsOneWidget);
    final homeScroll = find
        .descendant(
          of: find.byType(DashboardScreen),
          matching: find.byType(Scrollable),
        )
        .first;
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
    await tester.ensureVisible(addBookingShortcut);
    await tester.tap(addBookingShortcut);
    await tester.pumpAndSettle();
    expect(find.text('No bookings yet'), findsOneWidget);

    await tester.tap(_navigationLabel('Home'));
    await tester.pumpAndSettle();
    final calendarShortcut = find.widgetWithText(OutlinedButton, 'Calendar');
    await tester.ensureVisible(calendarShortcut);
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
}

Future<void> _showOnboarding(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  await tester.pumpWidget(const NotifyloopApp());
  expect(find.byType(NotifyloopLogo), findsOneWidget);
  expect(find.text('Bookings, payments & reminders'), findsOneWidget);
  await tester.pumpAndSettle();
}

Finder _navigationLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));
