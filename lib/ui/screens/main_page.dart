import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/provider/task_provider/task_notifier_provider.dart';
import 'package:task_manager/core/model/task.dart';
import 'package:task_manager/ui/common_widgets/show_dialog_widget.dart';
import 'package:task_manager/ui/screens/add_task_page.dart';
import 'package:task_manager/ui/screens/home_page.dart';
import 'package:task_manager/ui/screens/loading_page.dart';
import 'package:task_manager/ui/screens/setting_page.dart';
import 'package:task_manager/ui/screens/stats_page.dart';
import 'package:material_ui/material_ui.dart';

class MainPage extends ConsumerStatefulWidget {
  const MainPage({super.key});

  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  int selectAllToken = 0;
  int _currentBottomNavIndex = 0;
  int selectionResetToken = 0;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Set<String> selectedTaskids = {};
  bool get hasSelectedTasks => selectedTaskids.isNotEmpty;

  List<Task> _filterTasks(List<Task> tasks) {
    if (_searchQuery.isEmpty) return tasks;

    final taskList = tasks.where((task) {
      final title = task.title.toLowerCase();
      final description = task.description.toLowerCase();

      final result =
          title.contains(_searchQuery) || description.contains(_searchQuery);

      return result;
    }).toList();

    return taskList;
  }

  List<Widget> _buildScreens(List<Task> tasks) => [
    HomePage(
      task: _filterTasks(tasks),
      hasTasks: tasks.isNotEmpty,
      isSearching: _searchQuery.isNotEmpty,
      onSelectionChanged: handleSelectionChanged,
      selectionResetToken: selectionResetToken,
      selectAllToken: selectAllToken,
    ),
    StatsPage(tasks: tasks),
    SettingPage(),
  ];
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _selectAllVisibleTasks() {
    setState(() {
      selectAllToken++;
    });
  }

  void handleSelectionChanged(Set<String> taskIds) {
    setState(() {
      selectedTaskids = taskIds;
    });
  }

  void _cancelSelection() {
    setState(() {
      selectedTaskids.clear();
      selectionResetToken++;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(tasksProvider, ((previous, next) {
      next.whenOrNull(
        error: (error, stackTrace) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Something went wrong. please try again.'),
            ),
          );
        },
      );
    }));
    final tasks = ref.watch(tasksProvider);

    return tasks.when(
      data: (tasks) => Scaffold(
        appBar: appBar(context, tasks),
        floatingActionButton: _floatingActionButton(),
        bottomNavigationBar: bottomNavigationBar(),
        body: _buildScreens(tasks)[_currentBottomNavIndex],
      ),
      error: (error, st) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Failed to load tasks'),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(tasksProvider);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      loading: () => LoadingPage(),
    );
  }

  AppBar? appBar(BuildContext context, List<Task> tasks) {
    if (_currentBottomNavIndex == 0) {
      return _homePageAppBar();
    }
    if (_currentBottomNavIndex == 1) {
      return _statisticsAppbar();
    }
    if (_currentBottomNavIndex == 2) {
      return _settingAppbar();
    }
    return null;
  }

  AppBar _statisticsAppbar() {
    return AppBar(
      backgroundColor: Theme.of(context).primaryColor,
      title: Text(
        'Statistics',
        style: Theme.of(context).textTheme.titleLarge!
            .copyWith(color: Theme.of(context).colorScheme.onPrimary),
      ),
    );
  }

  AppBar _settingAppbar() {
    return AppBar(
      backgroundColor: Theme.of(context).primaryColor,
      title: Text(
        'Settings',
        style: Theme.of(context).textTheme.titleLarge!
            .copyWith(color: Theme.of(context).colorScheme.onPrimary),
      ),
    );
  }

  AppBar _homePageAppBar() {
    return AppBar(
      backgroundColor: Theme.of(context).primaryColor,
      title: Text(
        hasSelectedTasks
            ? '${selectedTaskids.length} Selected'
            : 'Task Manager',
        style: Theme.of(context).textTheme.titleLarge!.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 24,
        ),
      ),
      leading: hasSelectedTasks
          ? Padding(
              padding: EdgeInsetsGeometry.only(left: 10),
              child: IconButton(
                onPressed: _cancelSelection,
                icon: Icon(
                  Icons.close,
                  color: Theme.of(context).colorScheme.onPrimary,
                  size: 30,
                ),
              ),
            )
          : null,
      actions: [
        Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 5),
          child: Row(
            children: [
              if (hasSelectedTasks)
                IconButton(
                  onPressed: _selectAllVisibleTasks,
                  icon: Icon(
                    Icons.select_all,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 30,
                  ),
                  tooltip: 'Select all',
                ),
              if (hasSelectedTasks)
                IconButton(
                  onPressed: () {
                    AppDialog.show(
                      context: context,
                      title: 'Delete selected Tasks',
                      content:
                          'Are you sure you want to delete ${selectedTaskids.length} ${selectedTaskids.length == 1 ? 'task' : 'tasks'}',
                      onPressed: () async {
                        final success = await ref
                            .read(tasksProvider.notifier)
                            .deleteSelectedTasks(selectedTaskids);

                        if (!mounted) return;

                        if (!success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Failed to delete task'),
                            ),
                          );
                          return;
                        }
                        setState(() {
                          selectedTaskids.clear();
                          selectionResetToken++;
                        });
                        Navigator.of(context).pop();
                      },
                    );
                  },
                  icon: Icon(
                    Icons.delete,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 30,
                  ),
                ),
            ],
          ),
        ),
      ],
      bottom: _searchBar(),
    );
  }

  PreferredSizeWidget _searchBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(60),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: SizedBox(
          height: 45,
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _searchQuery = value.trim().toLowerCase();
              });
            },
            style: const TextStyle(color: Colors.white, fontSize: 15),
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
              prefixIcon: const Icon(Icons.search, color: Colors.white70),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                      icon: const Icon(Icons.close, color: Colors.white70),
                    )
                  : null,
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.10),
              contentPadding: EdgeInsets.zero,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _floatingActionButton() {
    return SizedBox(
      height: 75,
      width: 75,
      child: FloatingActionButton(
        shape: const CircleBorder(),
        onPressed: () async {
          final result = await showModalBottomSheet<Task>(
            context: context,
            isScrollControlled: true,
            useSafeArea: true,
            builder: (context) {
              return AddTaskPage();
            },
          );
          if (result != null) {
            final success = await ref
                .read(tasksProvider.notifier)
                .addTask(result);
            if (!mounted) return;
            if (!success) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to create task')),
              );
            }
          }
        },

        backgroundColor: Theme.of(context).primaryColor,
        child: Icon(
          Icons.add,
          color: Theme.of(context).colorScheme.onPrimary,
          size: 40,
        ),
      ),
    );
  }

  BottomNavigationBar bottomNavigationBar() {
    return BottomNavigationBar(
      selectedLabelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      unselectedLabelStyle: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
      backgroundColor: Theme.of(context)
          .bottomNavigationBarTheme
          .backgroundColor,
      selectedItemColor: Theme.of(context)
          .bottomNavigationBarTheme
          .selectedItemColor,
      unselectedItemColor: Theme.of(context)
          .bottomNavigationBarTheme
          .unselectedItemColor,
      currentIndex: _currentBottomNavIndex,
      onTap: (index) {
        setState(() {
          _currentBottomNavIndex = index;
        });
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.home, size: 40),
          label: 'Home',
        ),

        BottomNavigationBarItem(
          icon: Icon(Icons.bar_chart, size: 40),
          label: 'Stats',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.settings, size: 40),
          label: 'Settings',
        ),
      ],
    );
  }
}
