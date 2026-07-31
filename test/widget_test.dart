import 'package:flutter_test/flutter_test.dart';
import 'package:pengingatsederhana/main.dart';

void main() {
  testWidgets('ReminderApp should render without errors',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ReminderApp());
    await tester.pump();

    // Verify the app title is present
    expect(find.text('Pengingat'), findsOneWidget);

    // Verify filter chips are shown
    expect(find.text('Semua'), findsOneWidget);
    expect(find.text('Aktif'), findsOneWidget);
    expect(find.text('Selesai'), findsOneWidget);
  });
}
