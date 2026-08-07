import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pengingatsederhana/main.dart';
import 'package:pengingatsederhana/widgets/reminder_list_section.dart';

void main() {
  setUpAll(() async {
    // The app initializes locale data in main(); the test pumps the widget
    // directly, so initialize it here too (see lib/main.dart).
    await initializeDateFormatting('id_ID');
  });

  testWidgets('ReminderApp should render without errors',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ReminderApp());
    await tester.pump();

    // Verify the app header is present
    expect(find.text('PENGINGAT'), findsOneWidget);
    expect(find.text('Halo, selamat datang!'), findsOneWidget);
    // Nama pembuat tampil di sapaan header (baris About memakai teks gabungan)
    expect(find.text('Fabio Christanto'), findsOneWidget);

    // Verify filter tabs are shown (scoped to the list section, since
    // 'Aktif'/'Selesai' also appear as status-card labels in the header)
    final tabs = find.byType(ReminderListSection);
    expect(find.descendant(of: tabs, matching: find.text('Semua')), findsOneWidget);
    expect(find.descendant(of: tabs, matching: find.text('Aktif')), findsOneWidget);
    expect(find.descendant(of: tabs, matching: find.text('Selesai')), findsOneWidget);
  });

  testWidgets('Header should show compact app info and developer bio',
      (WidgetTester tester) async {
    await tester.pumpWidget(const ReminderApp());
    await tester.pump();

    // Info aplikasi & pembuat dalam satu baris ringkas di dalam header
    expect(find.text('Pengingat Sederhana • oleh Fabio Christanto'), findsOneWidget);
    expect(find.text('Fabio-5letters'), findsOneWidget);
  });
}
