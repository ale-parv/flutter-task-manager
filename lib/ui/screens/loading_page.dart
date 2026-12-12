import 'package:material_ui/material_ui.dart';

class LoadingPage extends StatelessWidget {
  const LoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      body: Center(
        child: Column(
          children: [
            const Spacer(),
            Icon(
              Icons.task_outlined,
              color: Theme.of(context).colorScheme.onPrimary,
              size: 85,
            ),
            SizedBox(height: 100),
            Text(
              'Task Manager',
              style: TextStyle(
                fontSize: 40,
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 20),
            Text(
              'Plan. Organize. Get things done.',
              style: TextStyle(
                fontSize: 18,
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            CircularProgressIndicator(
              color: Theme.of(context).colorScheme.onPrimary,
            ),
            SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
