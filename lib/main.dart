import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pengingatsederhana/screens/reminder_home_page.dart';
import 'package:pengingatsederhana/services/notification_service.dart';
import 'package:pengingatsederhana/theme/app_theme.dart';
import 'package:pengingatsederhana/theme/theme_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  await NotificationService().initialize();
  runApp(const ReminderApp());
}

class ReminderApp extends StatefulWidget {
  const ReminderApp({super.key});

  @override
  State<ReminderApp> createState() => _ReminderAppState();
}

class _ReminderAppState extends State<ReminderApp> {
  final _themeModeNotifier = ThemeModeNotifier();

  @override
  void dispose() {
    _themeModeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeModeProvider(
      notifier: _themeModeNotifier,
      child: ListenableBuilder(
        listenable: _themeModeNotifier,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Pengingat',
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: _themeModeNotifier.value,
            home: const ReminderHomePage(),
          );
        },
      ),
    );
  }
}
