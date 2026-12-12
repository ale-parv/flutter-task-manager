import 'package:material_ui/material_ui.dart';

class AboutAppPage extends StatefulWidget {
  const AboutAppPage({super.key});

  @override
  State<AboutAppPage> createState() => _AboutAppPageState();
}

class _AboutAppPageState extends State<AboutAppPage> {
  final Map<String, bool> _expandedItems = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColor,
        title: Text(
          'About App',
          style: Theme.of(context).textTheme.titleLarge!
              .copyWith(color: Theme.of(context).colorScheme.onPrimary),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.only(left: 20, right: 5, top: 40),
        child: Column(
          children: [
            _listTileWidget(
              context: context,
              title: 'App name',
              icon: Icons.task_alt_outlined,
              description: 'Task Manager',
            ),
            _listTileWidget(
              context: context,
              title: 'Version',
              icon: Icons.app_settings_alt,
              description: '1.0.0',
            ),
            _listTileWidget(
              expandable: true,
              context: context,
              title: 'Description',
              icon: Icons.message_outlined,
              description: 'Organize your tasks, manage priorities, and track your daily progress — all in one place',
            ),
            _listTileWidget(
              expandable: true,
              context: context,
              title: 'Developer',
              icon: Icons.person,
              description: 'Developed by Ale\nA personal project built with Flutter and Dart. Uses SQLite for local data storage, Riverpod for state management, and local notifications for task reminders.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _listTileWidget({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    bool expandable = false,
  }) {
    final isExpanded = expandable && (_expandedItems[title] ?? false);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        alignment: Alignment.topCenter,
        child: ListTile(
          titleAlignment: ListTileTitleAlignment.titleHeight,
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, size: 35),
          onTap: expandable
              ? () {
                  setState(() {
                    _expandedItems[title] = !isExpanded;
                  });
                }
              : null,
          title: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 5),
              Text(
                description,
                maxLines: isExpanded ? null : 1,
                overflow: isExpanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium!
                    .copyWith(fontSize: 16),
              ),
            ],
          ),
          trailing: expandable
              ? AnimatedRotation(
                  turns: isExpanded ? 0.25 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: const Icon(Icons.chevron_right),
                )
              : null,
        ),
      ),
    );
  }
}
