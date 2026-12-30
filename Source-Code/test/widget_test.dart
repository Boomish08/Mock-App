import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notifyloop/core/app.dart';
import 'package:notifyloop/core/app_theme.dart';
import 'package:notifyloop/core/widgets/notifyloop_logo.dart';

void main() {
  testWidgets('Onboarding pages transition to the app shell', (tester) async {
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
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        'notifyloop_onboarding_complete',
      ),
      isTrue,
    );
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
