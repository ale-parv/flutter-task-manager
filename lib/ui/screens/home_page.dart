import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/ui/common_widgets/category_button_list.dart';
import 'package:task_manager/core/provider/task_provider/task_notifier_provider.dart';
import 'package:task_manager/handler.dart';
import 'package:task_manager/core/model/task.dart';
import 'package:task_manager/ui/common_widgets/priority_container_widget.dart';
import 'package:task_manager/ui/screens/task_detail_page.dart';
import 'package:material_ui/material_ui.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({
    super.key,
    required this.task,
    required this.hasTasks,
    required this.isSearching,
    required this.onSelectionChanged,
    required this.selectionResetToken,
    required this.selectAllToken,
  });
  final List<Task> task;
  final Function(Set<String>) onSelectionChanged;
  final int selectionResetToken;
  final int selectAllToken;
  final bool hasTasks;
  final bool isSearching;

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _currentCategoryIndex = 0;
  final _categoriesTitle = ['All', 'Today', 'Upcoming', 'Completed'];

  late List<Task> initialTask = [];
  List<Task> sortedTask = [];

  Set<String> selectedTaskids = {};
  bool get isSelectionMode => selectedTaskids.isNotEmpty;

  void toggleTaskSelection(String taskId) {
    setState(() {
      if (selectedTaskids.contains(taskId)) {
        selectedTaskids.remove(taskId);
      } else {
        selectedTaskids.add(taskId);
      }
    });
    widget.onSelectionChanged(Set.from(selectedTaskids));
  }

  List<Task> sortedList(List<Task> tasks) {
    final result = List<Task>.from(tasks);

    result.sort((a, b) {
      if (a.isCompleted && !b.isCompleted) return 1;
      if (!a.isCompleted && b.isCompleted) return -1;
      return 0;
    });

    return result;
  }

  void _updateDisplay() {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    if (_currentCategoryIndex == 0) {
      sortedTask = sortedList(initialTask);
    }
    if (_currentCategoryIndex == 1) {
      sortedTask = initialTask
          .where(
            (element) =>
                element.date != null && Handler.isSameDay(element.date!, today),
          )
          .toList();
      sortedTask = sortedList(sortedTask);
    }

    if (_currentCategoryIndex == 2) {
      sortedTask = initialTask
          .where(
            ((element) =>
                element.date != null &&
                !element.date!.isBefore(today) &&
                !Handler.isSameDay(element.date!, today)),
          )
          .toList();
      sortedTask = sortedList(sortedTask);
    }
    if (_currentCategoryIndex == 3) {
      if (_currentCategoryIndex == 3) {
        sortedTask = initialTask
            .where((element) => element.isCompleted)
            .toList();
        sortedTask = sortedList(sortedTask);
      }
    }
  }

  String get _noStateMessage {
    if (!widget.hasTasks) {
      return 'No tasks yet. Create your first task!';
    }

    if (widget.isSearching) {
      return 'No tasks found. Try another search.';
    }

    switch (_currentCategoryIndex) {
      case 1:
        return 'No tasks scheduled for today.';
      case 2:
        return 'No upcoming tasks.';
      case 3:
        return 'No completed tasks yet.';
      default:
        return 'No tasks to display.';
    }
  }

  @override
  void initState() {
    super.initState();
    initialTask = widget.task;
    sortedTask = sortedList(initialTask);
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.task != widget.task) {
      initialTask = widget.task;
      _updateDisplay();
    }

    if (oldWidget.selectionResetToken != widget.selectionResetToken) {
      selectedTaskids.clear();
    }

    if (oldWidget.selectAllToken != widget.selectAllToken) {
      selectedTaskids = sortedTask.map((task) => task.id).toSet();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        widget.onSelectionChanged(Set.from(selectedTaskids));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _buildUI();
  }

  Widget _buildUI() {
    return Column(
      children: [
        CategoryButtonList(
          categories: _categoriesTitle,
          currentCategoryIndex: _currentCategoryIndex,
          onPressed: (index) {
            setState(() {
              _currentCategoryIndex = index;
              _updateDisplay();
            });
          },
        ),
        if (sortedTask.isEmpty)
          Expanded(
            child: _buildEmptyState(
              icon: Icons.task_alt,
              title: _noStateMessage,
              message: !widget.hasTasks
                  ? 'Your tasks will appear here once you create them.'
                  : widget.isSearching
                  ? 'Check your spelling or try a different keyword.'
                  : 'You can find your tasks here when they become available.',
            ),
          )
        else
          Expanded(
            child: ListView.separated(
              itemCount: sortedTask.length,
              itemBuilder: (context, index) {
                final task = sortedTask[index];
                final isSelected = selectedTaskids.contains(task.id);

                return taskWidget(context, task, isSelected);
              },
              separatorBuilder: (context, index) {
                return Divider(
                  thickness: 1.5,
                  color: Theme.of(context).colorScheme.outline,
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 70, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget taskWidget(BuildContext context, Task task, bool isSelected) {
    return Dismissible(
      key: ValueKey(task.id),
      direction: DismissDirection.horizontal,
      onDismissed: (direction) async {
        final success = await ref.read(tasksProvider.notifier).deleteTask(task);

        if (!mounted) return;
        if (!success) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Failed to save task')));
          return;
        }
        selectedTaskids.remove(task.id);
        _updateDisplay();
        widget.onSelectionChanged(Set.from(selectedTaskids));
      },
      child: GestureDetector(
        onLongPress: () {
          toggleTaskSelection(task.id);
        },
        onTap: () async {
          if (isSelectionMode) {
            toggleTaskSelection(task.id);
            return;
          }
          await Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => TaskDetailPage(task: task)),
          );
        },
        child: Container(
          color: isSelected
              ? Theme.of(context).colorScheme.outline
              : Colors.transparent,
          child: Row(
            children: [
              if (isSelectionMode)
                Transform.scale(
                  scale: 1.3,
                  child: Checkbox(
                    value: isSelected,
                    onChanged: (_) {
                      toggleTaskSelection(task.id);
                    },
                  ),
                ),
              Expanded(
                child: SizedBox(
                  height: 80,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16, right: 20),
                    child: Row(
                      children: [
                        _taskCheckBoxWidget(task),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 10),
                              _taskTitleWidget(task),
                              const SizedBox(height: 6),

                              _taskDetailsWidget(task),
                            ],
                          ),
                        ),

                        if (!task.isCompleted) ...[
                          const SizedBox(width: 8),
                          _trailingWidget(task),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _taskCheckBoxWidget(Task task) {
    return Transform.scale(
      scale: 1.8,
      child: Checkbox(
        activeColor: Theme.of(context).colorScheme.secondary,
        shape: CircleBorder(),
        side: BorderSide(color: Theme.of(context).colorScheme.secondary),
        value: task.isCompleted,
        onChanged: (value) async {
          final success = await ref
              .read(tasksProvider.notifier)
              .toggleCompletion(task);
          if (!mounted) return;
          if (!success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to edit Task')),
            );
            return;
          }

          _updateDisplay();
        },
      ),
    );
  }

  Widget _taskTitleWidget(Task task) {
    return Padding(
      padding: EdgeInsets.only(
        top: !task.isCompleted && task.date != null ? 0 : 15,
      ),
      child: Text(
        overflow: TextOverflow.ellipsis,
        task.title,
        maxLines: 1,
        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
          decorationColor: Theme.of(context).colorScheme.primary,
          color: task.isCompleted
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.onSurface,
          decoration: task.isCompleted
              ? TextDecoration.lineThrough
              : TextDecoration.none,
        ),
      ),
    );
  }

  Widget _taskDetailsWidget(Task task) {
    if (!task.isCompleted && task.date != null) {
      return Row(
        children: [
          Icon(Icons.calendar_month_outlined),
          SizedBox(width: 5),
          Expanded(
            child: Text(
              task.date == null ? '' : formatDate(task.date!),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall!
                  .copyWith(fontSize: 18),
            ),
          ),
        ],
      );
    }
    return SizedBox.shrink();
  }

  Widget _trailingWidget(Task task) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PriorityContainerWidget(getTask: task),
        SizedBox(
          width: 33,
          child: IconButton(
            onPressed: () async {
              final success = await ref
                  .read(tasksProvider.notifier)
                  .toggleFavorite(task);
              if (!mounted) return;
              if (!success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Failed to edit Task')),
                );
                return;
              }
            },
            icon: Icon(
              task.isFavorite ? Icons.star : Icons.star_border_outlined,
              color: Colors.orange,
              size: 35,
            ),
          ),
        ),
      ],
    );
  }
}
