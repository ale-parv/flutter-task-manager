import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/provider/theme_provider/shared_preferences_provider.dart';
import 'package:material_ui/material_ui.dart';

class ThemeNotifier extends AsyncNotifier<ThemeMode> {
  @override
  Future<ThemeMode> build() async {
    final prefs = ref.read(sharedPreferencesProvider);
    return await prefs.loadTheme();
  }

  Future<void> changeTheme(ThemeMode mode) async {
    state = AsyncData(mode);

    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.saveTheme(mode);
  }
}

final themeProvider = AsyncNotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);
