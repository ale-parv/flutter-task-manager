import 'package:material_ui/material_ui.dart';

class DropDownButtonFormFieldWidget<T> extends StatelessWidget {
  const DropDownButtonFormFieldWidget({
    super.key,
    required this.onChanged,
    required this.items,
    required this.icon,
    this.value,
    this.floatingLabelBehavior = FloatingLabelBehavior.never,
    this.hintText,
    this.labelText,
  });

  final FloatingLabelBehavior floatingLabelBehavior;
  final String? hintText;
  final String? labelText;
  final T? value;
  final ValueChanged<T?> onChanged;
  final List<DropdownMenuItem<T>> items;
  final Widget icon;
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField(
      initialValue: value,
      isExpanded: true,
      icon: icon,
      iconEnabledColor: Theme.of(context).colorScheme.onSurface,
      decoration: InputDecoration(
        floatingLabelBehavior: floatingLabelBehavior,
        hintText: hintText,
        hintStyle: Theme.of(context).textTheme.titleMedium,
        border: InputBorder.none,
        labelText: labelText,
        labelStyle: Theme.of(context).textTheme.titleMedium,
      ),
      items: items,
      onChanged: (value) {
        onChanged(value);
      },
    );
  }
}
