import 'package:material_ui/material_ui.dart';

class AppDialog {
  static Future<void> show({
    required BuildContext context,
    required,
    required String title,
    required String content,
    required VoidCallback onPressed,
  }) {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed:()=> onPressed(),
             
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
