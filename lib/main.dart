import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_theme.dart';
import 'state/app_state.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'ui/screens/home_screen.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  await NotificationService.checkExactAlarmPermission();
  final storage = StorageService();
  final appState = AppState(storage);

  // 🔔 Inizializza notifiche
 

  runApp(MyApp(appState));
}


class MyApp extends StatelessWidget {
  final AppState appState;
  const MyApp(this.appState, {super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: appState.bootstrap(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        return ChangeNotifierProvider.value(
          value: appState,
          child: MaterialApp(
            title: 'Lesson Organizer',
            theme: AppTheme.theme,
            debugShowCheckedModeBanner: false,
            home: const HomeScreen(),
          ),
        );
      },
    );
  }
}
