import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:you/main.dart';
import 'package:you/themes/theme_provider.dart';

void main() {
  testWidgets('MyApp se construit sans erreur', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const MyApp(),
      ),
    );

    // Vérifie simplement qu'un texte clé de lUI est présent
    expect(find.text('Y O U _ a n d _ M E'), findsOneWidget);
  });
}
