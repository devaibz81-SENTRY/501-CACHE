import 'package:flutter_test/flutter_test.dart';
import 'package:cache_501/main.dart';

void main() {
  testWidgets('App loads', (WidgetTester tester) async {
    await tester.pumpWidget(const App501Cache(showOnboarding: true));
    expect(find.text('501 Cache'), findsOneWidget);
  });
}
