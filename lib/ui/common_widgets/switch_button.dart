import 'package:material_ui/material_ui.dart';

class SwitchButton extends StatelessWidget {
  const SwitchButton({
    super.key,
    required this.value,
    required this.onChanged,
    this.scale = 1.3,
    this.context,
  });
  final bool value;
  final ValueChanged<bool> onChanged;
  final double? scale;
  final BuildContext? context;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: Switch(
        inactiveTrackColor: Theme.of(context).colorScheme.outline,
        thumbColor: WidgetStateProperty.all(
          Theme.of(context).colorScheme.onPrimary,
        ),

        activeThumbColor: Theme.of(context).colorScheme.primary,
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
