import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jonas_portfolio/main.dart';

void main() {
  testWidgets('Narrow layout, projects, language and theme', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 840);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Software Factory'), findsOneWidget);
    await tester.tap(find.text('Projekte ansehen'));
    await tester.pumpAndSettle();
    for (final name in ['Software Factory', 'Expensee', 'Blog App']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
    tester.view.physicalSize = const Size(1280, 2000);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    await tester.tap(find.byTooltip('Design wechseln'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Selected projects'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
