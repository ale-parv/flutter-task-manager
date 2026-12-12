import 'package:material_ui/material_ui.dart';

class CategoryButtonList extends StatelessWidget {
  const CategoryButtonList({
    super.key,
    required this.categories,
    required this.onPressed,
    required this.currentCategoryIndex,
  });

  final List<String> categories;
  final ValueChanged<int> onPressed;
  final int currentCategoryIndex;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.only(left: 15),
        margin: const EdgeInsets.only(bottom: 15),
        color: Theme.of(context).colorScheme.surface,
        child: Row(
          children: List.generate(
            categories.length,
            (index) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 15),
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 12,
                  ),
                  backgroundColor: index == currentCategoryIndex
                      ? Theme.of(context).colorScheme.primary
                      : Theme.of(context).colorScheme.surface,
                  foregroundColor: index == currentCategoryIndex
                      ? Theme.of(context).colorScheme.onPrimary
                      : Theme.of(context).colorScheme.onSurface,
                ),
                onPressed: () => onPressed(index),
                child: Text(
                  categories[index],
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
