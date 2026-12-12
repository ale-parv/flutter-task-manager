import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/ui/common_widgets/drop_down_button_form_field_widget.dart';
import 'package:task_manager/ui/common_widgets/pick_date_time_widget.dart';
import 'package:task_manager/ui/common_widgets/text_form_field_widget.dart';
import 'package:task_manager/core/provider/task_provider/task_notifier_provider.dart';
import 'package:task_manager/handler.dart';
import 'package:task_manager/core/model/task.dart';
import 'package:material_ui/material_ui.dart';

class EditTaskPage extends ConsumerStatefulWidget {
  const EditTaskPage({super.key, required this.task});
  final Task task;

  @override
  ConsumerState<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends ConsumerState<EditTaskPage> {
  late Task getTask;
  late Task editedTask;
  final TextEditingController _titleEditingController = TextEditingController();
  final TextEditingController _descriptionEditingController =
      TextEditingController();
  final _titleKeyValidation = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    getTask = widget.task;

    editedTask = Task(
      id: getTask.id,
      title: getTask.title,
      description: getTask.description,
      date: getTask.date,
      isCompleted: getTask.isCompleted,
      isFavorite: getTask.isFavorite,
      isArchive: getTask.isArchive,
      priorityTextType: getTask.priorityTextType,
    );

    _titleEditingController.text = editedTask.title;
    _descriptionEditingController.text = editedTask.description;
  }

  @override
  void dispose() {
    _titleEditingController.dispose();
    _descriptionEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(context),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.only(top: 30, left: 25, right: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 15),
                  child: Text(
                    'Title',
                    style: Theme.of(context).textTheme.titleMedium!
                        .copyWith(fontSize: 20),
                  ),
                ),
                SizedBox(height: 20),

                TextFormFieldWidget(
                  keyValidation: _titleKeyValidation,
                  textController: _titleEditingController,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a task title';
                    }
                    return null;
                  },
                  hintText: 'Task title...',
                ),
                SizedBox(height: 30),
                _selectDateWidget(),
                SizedBox(height: 30),
                _selectPriority(),
                SizedBox(height: 25),
                Padding(
                  padding: EdgeInsets.only(left: 15),
                  child: Text(
                    'Description (Optional)',
                    style: Theme.of(context).textTheme.titleMedium!
                        .copyWith(fontSize: 20),
                  ),
                ),
                SizedBox(height: 15),
                TextFormFieldWidget(
                  keyValidation: null,
                  textController: _descriptionEditingController,
                  validator: null,
                  minLine: 1,
                  maxLine: 8,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _saveTask() async {
    if (_titleKeyValidation.currentState?.validate() ?? false) {
      editedTask.title = _titleEditingController.text;
      editedTask.description = _descriptionEditingController.text;
      getTask = editedTask;
      final success = await ref
          .read(tasksProvider.notifier)
          .updateTask(getTask);

      if (!mounted) return;

      if (!success) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Failed to save task')));
        return;
      }

      Navigator.of(context).pop(getTask);
    }
  }

  AppBar _appBar(BuildContext context) {
    return AppBar(
      iconTheme: IconThemeData(size: 35, color: Colors.white),
      backgroundColor: Theme.of(context).primaryColor,

      title: Text(
        'Edit Task',
        style: Theme.of(context).textTheme.titleLarge!
            .copyWith(color: Theme.of(context).colorScheme.onPrimary),
      ),
      actions: [IconButton(onPressed: _saveTask, icon: Icon(Icons.check))],
    );
  }

  Widget _selectDateWidget() {
    return InkWell(
      onTap: () async {
        final selectedDateTime = await PickDateTimeWidget.pickDateTime(
          context: context,
          date: editedTask.date,
        );
        if (selectedDateTime != null && mounted) {
          setState(() {
            editedTask.date = selectedDateTime;
          });
        }
      },
      child: Row(
        children: [
          Icon(
            Icons.calendar_today_outlined,
            size: 35,
            color: Theme.of(context).colorScheme.onSurface,
          ),
          SizedBox(width: 25),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Due Date', style: Theme.of(context).textTheme.titleMedium),
              Text(
                editedTask.date == null
                    ? 'Optional'
                    : '${editedTask.date!.year}/${editedTask.date!.month}/${editedTask.date!.day} '
                          '${editedTask.date!.hour.toString().padLeft(2, '0')}:'
                          '${editedTask.date!.minute.toString().padLeft(2, '0')}',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w400,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ),
          Spacer(),
          if (editedTask.date != null)
            IconButton(
              onPressed: () {
                setState(() {
                  editedTask.date = null;
                });
              },
              icon: Icon(Icons.clear, size: 30),
            ),
        ],
      ),
    );
  }

  Widget _selectPriority() {
    return Row(
      children: [
        Icon(
          Icons.priority_high,
          size: 35,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        SizedBox(width: 25),
        SizedBox(
          width: MediaQuery.of(context).size.width * 0.73,
          child: DropDownButtonFormFieldWidget(
            value: editedTask.priorityTextType,
            labelText: 'Priority',
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: Theme.of(context).colorScheme.onSurface,
              size: 35,
            ),

            floatingLabelBehavior: FloatingLabelBehavior.always,
            onChanged: (value) {
              if (value != null) {
                editedTask.priorityTextType = value;
              }
            },
            items: [
              DropdownMenuItem(value: PriorityTextType.low, child: Text('Low')),
              DropdownMenuItem(
                value: PriorityTextType.medium,
                child: Text('Medium'),
              ),
              DropdownMenuItem(
                value: PriorityTextType.high,
                child: Text('High'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
