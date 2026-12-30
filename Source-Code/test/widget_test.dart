import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notifyloop/core/app.dart';
import 'package:notifyloop/core/app_theme.dart';

void main() {
  testWidgets('App shell renders navigation', (tester) async {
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
    expect(find.text('RainWater'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
