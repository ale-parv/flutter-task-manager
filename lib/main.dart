import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/services/notification_service.dart';
import 'package:task_manager/core/provider/theme_provider/theme_mode_provider.dart';
import 'package:task_manager/ui/screens/main_page.dart';
import 'package:task_manager/ui/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(themeProvider);
    return theme.when(
      data: (theme) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: theme,
          home: MainPage(),
        );
      },
      error: (error, stackTrace) => Center(child: Text('Failed to load theme')),
      loading: () => const CircularProgressIndicator(),
    );
  }
}
