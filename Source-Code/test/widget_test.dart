import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notifyloop/core/app.dart';
import 'package:notifyloop/core/app_theme.dart';
import 'package:notifyloop/core/widgets/notifyloop_logo.dart';

void main() {
  testWidgets('Animated splash transitions to the app shell', (tester) async {
    await tester.pumpWidget(const NotifyloopApp());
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
    expect(find.byType(NotifyloopLogo), findsOneWidget);
    expect(find.text('Notifyloop'), findsOneWidget);

    expect(find.text('Bookings, payments & reminders'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
