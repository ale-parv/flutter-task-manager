import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/services/notification_service.dart';

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
