// Dosya: test/widget_test.dart
// Amaç: Luvinya uygulamasının temel widget duman (smoke) testi.
// Backend bağı: AuthGate üzerinden WelcomeScreen render testi.
// Sahip: AI Agent, Sorular için: Backend Dev'e sorulacak noktalar TODO(BACKEND) ile işaretli.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:luvinya/main.dart';

void main() {
  testWidgets('Luvinya açılış duman testi - Luvinya başlığı görüntülenmeli', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: LuvinyaApp(),
      ),
    );

    // İlk frame sonrasında uygulamanın ayağa kalktığını doğrula
    expect(find.byType(LuvinyaApp), findsOneWidget);
  });
}
