import 'package:task_manager/ui/common_widgets/category_button_list.dart';
import 'package:task_manager/handler.dart';
import 'package:task_manager/core/model/task.dart';
import 'package:material_ui/material_ui.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key, required this.tasks});
  final List<Task> tasks;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  final List<String> _categories = ['This Week', 'This Month', 'All Time'];
  int _currentCategoryIndex = 0;
  List<Task> _tasks = [];
  List<Task> _sortedTasks = [];

  int _tasksLength = 0;
  int _completedTasksLength = 0;

  int _lowPriority = 0;
  int _mediumPPriority = 0;
  int _highPriority = 0;

  int _getCompletedTasks() {
    var completedTasks = _sortedTasks
        .where((e) => e.isCompleted == true)
        .toList();
    return _completedTasksLength = completedTasks.length;
  }

  int get _maxPriorityCount {
    return [
      _lowPriority,
      _mediumPPriority,
      _highPriority,
    ].reduce((a, b) => a > b ? a : b);
  }

  void _updateDisplay() {
    if (_currentCategoryIndex == 0) {
      _sortedTasks = _tasks
          .where((e) => e.date != null && Handler.isThisWeek(e.date!))
          .toList();
      _tasksLength = _sortedTasks.length;
      _getCompletedTasks();
      _getPriorityData();
    }
    if (_currentCategoryIndex == 1) {
      _sortedTasks = _tasks
          .where((e) => e.date != null && Handler.isThisMonth(e.date!))
          .toList();
      _tasksLength = _sortedTasks.length;
      _getCompletedTasks();
      _getPriorityData();
    }
    if (_currentCategoryIndex == 2) {
      _sortedTasks = _tasks;
      _tasksLength = _sortedTasks.length;
      _getCompletedTasks();
      _getPriorityData();
    }
  }

  void _getPriorityData() {
    final List<Task> lowPrioritytasks = _sortedTasks
        .where(((e) => e.priorityTextType == PriorityTextType.low))
        .toList();
    final List<Task> mediumPrioritytasks = _sortedTasks
        .where(((e) => e.priorityTextType == PriorityTextType.medium))
        .toList();
    final List<Task> highPrioritytasks = _sortedTasks
        .where(((e) => e.priorityTextType == PriorityTextType.high))
        .toList();
    _lowPriority = lowPrioritytasks.length;
    _mediumPPriority = mediumPrioritytasks.length;
    _highPriority = highPrioritytasks.length;
  }

  @override
  void initState() {
    super.initState();
    _tasks = widget.tasks;
    _updateDisplay();
  }

  @override
  void didUpdateWidget(covariant StatsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tasks != widget.tasks) {
      _tasks = widget.tasks;
      _updateDisplay();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CategoryButtonList(
            categories: _categories,
            onPressed: (index) {
              setState(() {
                _currentCategoryIndex = index;
                _updateDisplay();
              });
            },
            currentCategoryIndex: _currentCategoryIndex,
          ),
          Padding(
            padding: EdgeInsets.only(left: 25, right: 25, top: 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: _completionProgress()),
                SizedBox(height: 20),
                Center(child: _completedDetails()),

                Padding(
                  padding: EdgeInsets.only(top: 50, bottom: 20),
                  child: Text(
                    'By Priority',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                _priorityBar(PriorityTextType.high, _highPriority),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: _priorityBar(
                    PriorityTextType.medium,
                    _mediumPPriority,
                  ),
                ),
                _priorityBar(PriorityTextType.low, _lowPriority),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _completionProgress() {
    final double progress = _tasksLength == 0
        ? 0
        : _completedTasksLength / _tasksLength;

    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          height: 150,
          width: 150,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 18,
            strokeCap: StrokeCap.round,
            backgroundColor: Colors.deepPurple.shade100,
            color: Colors.green,
          ),
        ),
        Text(
          ' ${(progress * 100).round()}%',
          style: Theme.of(context).textTheme.titleLarge!.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 30,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _completedDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Completed', style: Theme.of(context).textTheme.bodyLarge),
        Text(
          '$_completedTasksLength of $_tasksLength tasks',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    );
  }

  Widget _priorityBar(PriorityTextType priority, int number) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: 85,
          child: Text(
            priority.text,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),

        Expanded(
          child: Padding(
            padding: EdgeInsets.only(left: 10, right: 12),
            child: LinearProgressIndicator(
              value: _maxPriorityCount == 0 ? 0 : number / _maxPriorityCount,
              minHeight: 20,
              borderRadius: BorderRadius.circular(20),
              color: priority.color,
              backgroundColor: Theme.of(context).colorScheme.surface,
            ),
          ),
        ),
        Text('$number', style: Theme.of(context).textTheme.titleSmall),
      ],
    );
  }
}
