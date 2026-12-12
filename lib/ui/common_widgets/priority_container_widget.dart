import 'package:task_manager/core/model/task.dart';
import 'package:material_ui/material_ui.dart';

class PriorityContainerWidget extends StatelessWidget {
  const PriorityContainerWidget({super.key, required this.getTask});
  final Task getTask;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(right: 15, left: 15, top: 1, bottom: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        color: getTask.priorityTextType.color.withValues(alpha: 0.29),
      ),
      child: Row(
        children: [
          Text(
            getTask.priorityTextType.text,
            style: Theme.of(context).textTheme.bodyLarge!
                .copyWith(color: getTask.priorityTextType.color),
          ),
        ],
      ),
    );
  }
}
