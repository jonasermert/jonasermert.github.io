import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jonas_portfolio/main.dart';

void main() {
  testWidgets('Narrow layout, projects, language and theme', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 840);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(FilledButton), findsNothing);
    for (final name in ['Software Factory', 'Expensee', 'Blog App']) {
      expect(find.text(name), findsOneWidget);
    }
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
    tester.view.physicalSize = const Size(1280, 2000);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    await tester.tap(find.byTooltip('Toggle theme'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    expect(find.text('Selected projects'), findsOneWidget);
    await tester.tap(find.text('DE'));
    await tester.pumpAndSettle();
    expect(find.text('Ausgewählte Projekte'), findsOneWidget);
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(find.text('Selected projects'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Theme choice survives a reload', (tester) async {
    SharedPreferences.setMockInitialValues({});
    Future<void> load() async {
      SharedPreferences.resetStatic();
      final stored = await SharedPreferences.getInstance();
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [prefs.overrideWithValue(stored)],
          child: const App(),
        ),
      );
      await tester.pumpAndSettle();
    }

    await load();
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();
    await load();
    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
    await tester.tap(find.byIcon(Icons.light_mode_outlined));
    await tester.pumpAndSettle();
    await load();
    expect(find.byIcon(Icons.dark_mode_outlined), findsOneWidget);
  });
}
