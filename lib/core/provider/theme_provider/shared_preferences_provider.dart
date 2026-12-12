import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/database/theme_mode_setting/theme_mode_setting.dart';

final sharedPreferencesProvider = Provider<ThemeService>((ref) {
  return ThemeService();
});
