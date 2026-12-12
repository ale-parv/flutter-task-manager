import 'package:material_ui/material_ui.dart';

class TextFormFieldWidget extends StatelessWidget {
  const TextFormFieldWidget({
    super.key,
    required this.keyValidation,
    required this.textController,
    required this.validator,
    this.hintText,
    this.minLine,
    this.maxLine,
  });
  final String? hintText;
  final Key? keyValidation;
  final TextEditingController? textController;
  final String? Function(String?)? validator;
  final int? minLine;
  final int? maxLine;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: keyValidation,
      child: TextFormField(
        keyboardType: TextInputType.multiline,
        minLines: minLine,
        maxLines: maxLine,
        validator: validator,
        controller: textController,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: Theme.of(context).textTheme.titleLarge!
              .copyWith(color: Theme.of(context).colorScheme.primary),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }
}
