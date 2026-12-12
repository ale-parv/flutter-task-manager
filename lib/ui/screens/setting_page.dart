import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/provider/notification_provider/notification_enabled_provider.dart';
import 'package:task_manager/ui/common_widgets/drop_down_button_form_field_widget.dart';
import 'package:task_manager/core/provider/task_provider/task_notifier_provider.dart';
import 'package:task_manager/core/provider/theme_provider/theme_mode_provider.dart';
import 'package:task_manager/handler.dart';
import 'package:task_manager/ui/common_widgets/show_dialog_widget.dart';
import 'package:task_manager/ui/common_widgets/switch_button.dart';
import 'package:task_manager/ui/screens/about_app_page.dart';
import 'package:material_ui/material_ui.dart';

class SettingPage extends ConsumerStatefulWidget {
  const SettingPage({super.key});
  @override
  ConsumerState<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends ConsumerState<SettingPage> {
  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(tasksProvider);
    final notificationEnabled = ref.watch(notificationEnabledProvider);
    var isNotifOn = notificationEnabled.value;
    return Padding(
      padding: EdgeInsets.only(left: 25, right: 25, top: 20),
      child: Column(
        children: List.generate(SettingTileWidget.values.length, ((index) {
          final setting = SettingTileWidget.values[index];
          final IconData icon = SettingTileWidget.values.elementAt(index).icon;
          final String title = SettingTileWidget.values.elementAt(index).title;

          return tasks.when(
            data: (task) => Visibility(
              visible:
                  setting == SettingTileWidget.resetAllData &&
                          !task.isNotEmpty ||
                      setting == SettingTileWidget.clearCompletedTasks &&
                          !task.any((e) => e.isCompleted)
                  ? false
                  : true,
              child: InkWell(
                onTap: () => _onTap(setting, context, isNotifOn),
                child: SizedBox(
                  height: 80,
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        color:
                            setting == SettingTileWidget.clearCompletedTasks ||
                                setting == SettingTileWidget.resetAllData
                            ? Theme.of(context).colorScheme.error
                            : Theme.of(context).colorScheme.onSurface,
                        size: 35,
                      ),
                      SizedBox(width: 30),
                      Expanded(
                        child: Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium!
                              .copyWith(
                                fontWeight: FontWeight.bold,
                                color:
                                    setting ==
                                            SettingTileWidget
                                                .clearCompletedTasks ||
                                        setting ==
                                            SettingTileWidget.resetAllData
                                    ? Theme.of(context).colorScheme.error
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                        ),
                      ),
                      _buildTrailing(index),
                    ],
                  ),
                ),
              ),
            ),
            error: (error, stackTrace) => Text('something went wrong'),
            loading: () => Center(child: CircularProgressIndicator()),
          );
        })),
      ),
    );
  }

  Future<void> _onTap(
    SettingTileWidget setting,
    BuildContext context,
    bool? isNotifOn,
  ) async {
    switch (setting) {
      case SettingTileWidget.theme:
        return;
      case SettingTileWidget.notification:
        return _onNotificationTap(isNotifOn);
      case SettingTileWidget.aboutApp:
        return _onAboutAppTap();
      case SettingTileWidget.clearCompletedTasks:
        return _onclearCompletedTasksTap();
      case SettingTileWidget.resetAllData:
        return _onResetAllDataTap();
    }
  }

  Future<void> _onNotificationTap(bool? isNotifOn) async {
    if (isNotifOn != null) {
      final hasAccess = await ref
          .read(notificationEnabledProvider.notifier)
          .setEnabled(!isNotifOn);

      if (!mounted) return;

      if (!hasAccess) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Unable to enable notifications. Notification permission could not be granted. Please check your device settings and try again.",
            ),
          ),
        );
        return;
      }
    }
  }

  Future<void> _onAboutAppTap() {
    return Navigator.of(context)
        .push(MaterialPageRoute(builder: (context) => AboutAppPage()));
  }

  Future<void> _onclearCompletedTasksTap() {
    return AppDialog.show(
      context: context,
      title: 'Clear Completed Tasks',
      content: 'Are you sure you want to clear all completed tasks?',
      onPressed: () async {
        final success = await ref
            .read(tasksProvider.notifier)
            .deleteCompletedTasks();
        if (!context.mounted) return;
        if (success) {
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete completed tasks')),
          );
        }
      },
    );
  }

  Future<void> _onResetAllDataTap() {
    return AppDialog.show(
      context: context,
      title: 'Clear All Tasks',
      content: 'Are you sure you want to Clear all tasks?',
      onPressed: () async {
        final success = await ref.read(tasksProvider.notifier).deleteAllTasks();
        if (!context.mounted) return;
        if (success) {
          Navigator.of(context).pop();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to delete all tasks')),
          );
        }
      },
    );
  }

  Widget _buildTrailing(int index) {
    final theme = ref.watch(themeProvider);
    final setting = SettingTileWidget.values[index];
    switch (setting) {
      case SettingTileWidget.theme:
        return theme.when(
          data: (theme) => SizedBox(
            width: theme == ThemeMode.light || theme == ThemeMode.dark
                ? 86
                : 165,
            child: DropDownButtonFormFieldWidget<ThemeMode>(
              value: theme,
              icon: Icon(
                Icons.keyboard_arrow_right,
                color: Theme.of(context).colorScheme.outline,
                size: 35,
              ),
              onChanged: (value) async {
                if (value != null) {
                  await ref.read(themeProvider.notifier).changeTheme(value);
                }
              },
              items: [
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text(
                    'System Default',
                    overflow: TextOverflow.visible,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
          error: (error, st) => Text("Couldn't load theme settings"),
          loading: () => CircularProgressIndicator(),
        );
      case SettingTileWidget.notification:
        return _notificationEnabled();
      case SettingTileWidget.aboutApp:
        return _commonIconWidget(null);
      case SettingTileWidget.clearCompletedTasks:
        return _commonIconWidget(Colors.red);
      case SettingTileWidget.resetAllData:
        return _commonIconWidget(Colors.red);
    }
  }

  Widget _notificationEnabled() {
    final notificationEnabled = ref.watch(notificationEnabledProvider);
    return notificationEnabled.when(
      data: (enabled) {
        return SwitchButton(
          scale: 1.1,
          value: enabled,
          onChanged: (value) {
            _onNotificationTap(!value);
          },
        );
      },
      loading: () => SizedBox(
        height: 15,
        width: 15,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Text('Could not load notification settings'),
    );
  }

  Widget _commonIconWidget(Color? color) {
    return Icon(
      Icons.chevron_right,
      color: color ?? Theme.of(context).colorScheme.outline,
      size: 35,
    );
  }
}
