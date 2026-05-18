import 'package:flutter_test/flutter_test.dart';
import 'package:retrofighter/main.dart';

void main() {
  testWidgets('App launches to title screen', (WidgetTester tester) async {
    await tester.pumpWidget(const RetroFighterApp());
    await tester.pump();
    expect(find.text('RETRO'), findsOneWidget);
  });
}
