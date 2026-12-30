import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notifyloop/core/app.dart';

void main() {
  testWidgets('App shell renders navigation', (tester) async {
    await tester.pumpWidget(const NotifyloopApp());
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));

    expect(app.title, 'Notifyloop');
    expect(app.theme?.colorScheme.primary, const Color(0xFF6247F5));
    expect(app.theme?.textTheme.bodyMedium?.fontFamily, 'Plus Jakarta Sans');
    expect(find.text('RainWater'), findsOneWidget);
    expect(find.text('Calculate'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
  });
}
