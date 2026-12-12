import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:task_manager/ui/common_widgets/drop_down_button_form_field_widget.dart';
import 'package:task_manager/ui/common_widgets/pick_date_time_widget.dart';
import 'package:task_manager/ui/common_widgets/switch_button.dart';
import 'package:task_manager/ui/common_widgets/text_form_field_widget.dart';
import 'package:task_manager/handler.dart';
import 'package:task_manager/core/model/task.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

class AddTaskPage extends ConsumerStatefulWidget {
  const AddTaskPage({super.key});

  @override
  ConsumerState<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends ConsumerState<AddTaskPage> {
  final double iconSize = 30;
  final FontWeight fontWeight = FontWeight.bold;
  final TextEditingController _titleTextController = TextEditingController();
  final TextEditingController _descriptionTextController =
      TextEditingController();
  final _titleKeyValidation = GlobalKey<FormState>();

  bool _isFavorite = false;
  PriorityTextType priority = PriorityTextType.medium;
  DateTime? _date;

  final Uuid uuid = Uuid();

  @override
  void dispose() {
    _titleTextController.dispose();
    _descriptionTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 25,
        right: 25,
        top: 15,
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            _titleWidget(context),
            const SizedBox(height: 20),
            TextFormFieldWidget(
              keyValidation: _titleKeyValidation,
              textController: _titleTextController,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a task title';
                }
                return null;
              },
              hintText: 'Task title...',
            ),
            SizedBox(height: 10),
            TextFormFieldWidget(
              keyValidation: null,
              textController: _descriptionTextController,
              validator: null,
              hintText: 'Description (Optional)',
              minLine: 1,
              maxLine: 8,
            ),
            const SizedBox(height: 35),
            _selectDateTime(iconSize, fontWeight, context),
            const SizedBox(height: 15),
            _selectPriorityWidget(iconSize, fontWeight, context),
            const SizedBox(height: 15),
            _addFavoriteWidget(iconSize, fontWeight, context),
            const SizedBox(height: 30),
            _elevatedButton(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _titleWidget(BuildContext context) {
    return Row(
      children: [
        Text(
          'Add New Task',
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(fontSize: 28),
        ),
        const Spacer(),
        IconButton(
          icon: Icon(
            Icons.close,
            color: Theme.of(context).colorScheme.onSurface,
            size: 34,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ],
    );
  }

  Widget _selectDateTime(
    double iconSize,
    FontWeight fontWeight,
    BuildContext context,
  ) {
    return InkWell(
      onTap: () async {
        final selectedDateTime = await PickDateTimeWidget.pickDateTime(
          context: context,
          date: _date,
        );

        if (selectedDateTime != null && mounted) {
          setState(() {
            _date = selectedDateTime;
          });
        }
      },
      child: Row(
        children: [
          Icon(
            Icons.calendar_month_outlined,
            size: iconSize,
            fontWeight: fontWeight,
          ),
          const SizedBox(width: 10),
          Text('Due Date', style: Theme.of(context).textTheme.titleMedium),
          const Spacer(),
          Row(
            children: [
              Text(
                _date == null
                    ? 'Optional'
                    : '${_date!.year}/${_date!.month}/${_date!.day} '
                          '${_date!.hour.toString().padLeft(2, '0')}:'
                          '${_date!.minute.toString().padLeft(2, '0')}',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                  fontWeight: FontWeight.w400,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios, size: 20),
            ],
          ),
        ],
      ),
    );
  }

  Widget _selectPriorityWidget(
    double iconSize,
    FontWeight fontWeight,
    BuildContext context,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.add_alert_outlined, size: iconSize, fontWeight: fontWeight),
        SizedBox(width: 10),
        Text('Priority', style: Theme.of(context).textTheme.titleMedium),
        Spacer(),
        SizedBox(
          width: 128,
          child: DropDownButtonFormFieldWidget(
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: Theme.of(context).colorScheme.onSurface,
              size: 35,
            ),
            hintText: 'Priority',
            labelText: priority.text,
            floatingLabelBehavior: FloatingLabelBehavior.never,

            onChanged: (value) {
              if (value != null) {
                setState(() {
                  priority = value;
                });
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

  Widget _addFavoriteWidget(
    double iconSize,
    FontWeight fontWeight,
    BuildContext context,
  ) {
    return InkWell(
      onTap: () {
        setState(() {
          _isFavorite = !_isFavorite;
        });
      },
      child: Row(
        children: [
          Icon(
            Icons.star_border_outlined,
            size: iconSize,
            fontWeight: fontWeight,
          ),
          SizedBox(width: 10),
          Text(
            'Add to Favorites',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const Spacer(),
          SwitchButton(
            value: _isFavorite,
            onChanged: (value) {
              setState(() {
                _isFavorite = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _elevatedButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 65,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        onPressed: () async {
          if (_titleKeyValidation.currentState?.validate() ?? false) {
            final createdTask = Task(
              date: _date,
              title: _titleTextController.text,
              description: _descriptionTextController.text,
              isCompleted: false,
              isFavorite: _isFavorite,
              isArchive: false,
              priorityTextType: priority,
              id: uuid.v4(),
            );
            Navigator.of(context).pop(createdTask);
          }
        },
        child: Text(
          'Add Task',
          style: Theme.of(context).textTheme.bodyLarge!
              .copyWith(color: Colors.white),
        ),
      ),
    );
  }
}
