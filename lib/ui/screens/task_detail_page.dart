import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/core/provider/task_provider/task_notifier_provider.dart';
import 'package:task_manager/core/model/task.dart';
import 'package:task_manager/ui/common_widgets/priority_container_widget.dart';
import 'package:task_manager/ui/screens/edit_task_page.dart';
import 'package:material_ui/material_ui.dart';

class TaskDetailPage extends ConsumerStatefulWidget {
  const TaskDetailPage({super.key, required this.task});
  final Task task;

  @override
  ConsumerState<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends ConsumerState<TaskDetailPage> {
  late Task getTask;
  final Map<String, bool> _expandedItems = {};
  @override
  void initState() {
    super.initState();
    getTask = widget.task;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(
              left: 25,
              right: 25,
              top: 25,
              bottom: 35,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _titleWidget(),
                const SizedBox(height: 10),
                _priorityAndFavoriteWidget(),
                const SizedBox(height: 15),

                _taskDetails(
                  'Due Date',
                  getTask.date == null
                      ? 'No date Selected'
                      : '${getTask.date!.year}/${getTask.date!.month}/${getTask.date!.day} '
                            '${getTask.date!.hour.toString().padLeft(2, '0')}:'
                            '${getTask.date!.minute.toString().padLeft(2, '0')}',
                  Icons.calendar_today_outlined,
                  false,
                ),

                _taskDetails(
                  'Stats',
                  getTask.isCompleted ? 'Completed' : 'Not Completed',
                  Icons.check_box_outlined,
                  false,
                ),

                _taskDetails(
                  'Description',
                  getTask.description,
                  Icons.menu,
                  true,
                ),
              ],
            ),
          ),
        ),
      ),

      bottomNavigationBar: getTask.isCompleted
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(left: 25, right: 25, bottom: 25),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                    onPressed: () async {
                      final success = await ref
                          .read(tasksProvider.notifier)
                          .toggleCompletion(getTask);

                      if (!mounted) return;

                      if (!success) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Failed to edit Task')),
                        );
                        return;
                      }

                      setState(() {
                        getTask = getTask.copyWith(isCompleted: true);
                      });

                      Navigator.of(context).pop(getTask);
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.task_alt_rounded,
                          color: Theme.of(context).colorScheme.onPrimary,
                          size: 35,
                        ),
                        const SizedBox(width: 15),
                        Text(
                          'Mark as Completed',
                          style: Theme.of(context).textTheme.titleLarge!
                              .copyWith(
                                color: Theme.of(context).colorScheme.onPrimary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  AppBar _appBar() {
    return AppBar(
      leading: IconButton(
        onPressed: () {
          Navigator.of(context).pop<Task>(getTask);
        },
        icon: Icon(Icons.arrow_back_outlined),
      ),
      iconTheme: IconThemeData(color: Colors.white, size: 35),
      backgroundColor: Theme.of(context).primaryColor,
      actions: [
        IconButton(
          onPressed: () async {
            final editedTask = await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => EditTaskPage(task: getTask),
              ),
            );
            if (editedTask != null) {
              setState(() {
                getTask = editedTask;
              });
            }
          },
          icon: Icon(Icons.edit_outlined),
        ),
      ],
    );
  }

  Widget _titleWidget() {
    return Text(
      getTask.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 30),
    );
  }

  Widget _priorityAndFavoriteWidget() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text('Priority:'),
        SizedBox(width: 15),
        PriorityContainerWidget(getTask: getTask),
        const Spacer(),
        IconButton(
          onPressed: () async {
            final success = await ref
                .read(tasksProvider.notifier)
                .toggleFavorite(getTask);
            if (!mounted) return;
            if (!success) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to edit Task')),
              );
              return;
            }
            setState(() {
              getTask = getTask.copyWith(isFavorite: !getTask.isFavorite);
            });
          },
          icon: Icon(
            getTask.isFavorite == true ? Icons.star : Icons.star_border,
            color: Colors.yellow[800],
            size: 35,
          ),
        ),
      ],
    );
  }

  Widget _taskDetails(
    String title,
    String details,
    IconData icons,
    bool expandable,
  ) {
    final isExpanded = expandable && (_expandedItems[title] ?? false);
    return InkWell(
      onTap: expandable && getTask.description.isNotEmpty
          ? () {
              setState(() {
                _expandedItems[title] = !isExpanded;
              });
            }
          : null,
      child: Padding(
        padding: EdgeInsets.only(top: 15, bottom: 15, right: 20),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icons,
                size: 35,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              SizedBox(width: 25),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleSmall!
                          .copyWith(fontWeight: FontWeight.w600, fontSize: 22),
                    ),
                    SizedBox(height: 4),
                    Text(
                      details,

                      style: Theme.of(context).textTheme.titleSmall,
                      softWrap: true,

                      maxLines: isExpanded ? null : 1,
                      overflow: isExpanded
                          ? TextOverflow.visible
                          : TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
