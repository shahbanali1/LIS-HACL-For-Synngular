import 'package:flutter/material.dart';

class FormattedTextField extends StatelessWidget {
  final String inputFormat;
  final String placeholderCharacter;
  final InputDecoration decoration;
  final TextEditingController controller;
  final ValueChanged<String> onChange;
  final bool readOnly = false;

  const FormattedTextField(
      {super.key,
      required this.inputFormat,
      this.placeholderCharacter = "x",
      required this.decoration,
      required this.controller,
      required this.onChange,
      readOnly = false});

  @override
  Widget build(BuildContext context) {
    var lastTextSize = 0;

    return TextField(
      controller: controller,
      decoration: decoration,
      readOnly: readOnly,
      maxLength: inputFormat.length,
      textAlignVertical: TextAlignVertical.center,
      cursorColor: Colors.white,
      style: const TextStyle(color: Colors.white, fontSize: 14),
      onChanged: (changedText) {
        if (changedText.length < lastTextSize) {
          if (inputFormat[changedText.length] != placeholderCharacter) {
            controller.selection = TextSelection.fromPosition(
                TextPosition(offset: controller.text.length));
          }
        } else {
          // its typing
          if (changedText.length >= lastTextSize) {
            var position = changedText.length;

            if ((inputFormat[position - 1] != placeholderCharacter) &&
                (changedText[position - 1] != inputFormat[position - 1])) {
              controller.text = _buildText(changedText);
            }

            if (inputFormat[position] != placeholderCharacter) {
              controller.text = "${controller.text}${inputFormat[position]}";
            }
          }

          // Android on change resets cursor position(cursor goes to 0)
          // so you have to check if it reset, then put in the end(just on android)
          // as IOS bugs if you simply put it in the end

          if (controller.selection.start < controller.text.length) {
            controller.selection = TextSelection.fromPosition(
                TextPosition(offset: controller.text.length));
          }
        }

        // update cursor position
        lastTextSize = controller.text.length;

        onChange(controller.text);
      },
    );
  }

  String _buildText(String text) {
    var result = "";

    for (int i = 0; i < text.length - 1; i++) {
      result += text[i];
    }

    result += inputFormat[text.length - 1];
    result += text[text.length - 1];

    return result;
  }
}
