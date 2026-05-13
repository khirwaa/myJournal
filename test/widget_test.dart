import 'package:flutter_test/flutter_test.dart';
import 'package:my_journal/main.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const MyJournalApp());
    await tester.pump();
  });
}
