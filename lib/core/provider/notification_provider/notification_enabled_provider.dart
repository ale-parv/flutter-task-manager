import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/provider/notification_provider/notification_service_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

final notificationEnabledProvider =
    AsyncNotifierProvider<NotificationEnabledNotifier, bool>(
      NotificationEnabledNotifier.new,
    );

class NotificationEnabledNotifier extends AsyncNotifier<bool> {
  static const _key = 'notifications_enabled';

  @override
  Future<bool> build() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_key) ?? false;
  }

  Future<bool> setEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();

    if (enabled) {
      final notificationService = ref.read(notificationServiceProvider);
      final granted = await notificationService.requestNotificationPermission();
      if (granted == false) {
        return false;
      }

    }

    await prefs.setBool(_key, enabled);
    state = AsyncData(enabled);

    if (!enabled) {
      final notificationService = ref.read(notificationServiceProvider);
      await notificationService.cancelAllNotifications();
    }
    return true;
  }
  
}
