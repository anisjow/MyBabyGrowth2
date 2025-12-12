import 'package:flutter/material.dart';


class FormFieldWidget extends StatelessWidget {
final TextEditingController controller;
final String label;
final String? hintText;
final int maxLines;
final TextCapitalization textCapitalization;
final ValueChanged<String>? onChanged;


const FormFieldWidget({Key? key, required this.controller, required this.label, this.hintText, this.maxLines = 1, this.textCapitalization = TextCapitalization.none, this.onChanged}) : super(key: key);


@override
Widget build(BuildContext context) {
return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
const SizedBox(height: 8),
TextFormField(controller: controller, textCapitalization: textCapitalization, maxLines: maxLines, onChanged: onChanged, decoration: InputDecoration(hintText: hintText)),
]);
}
}