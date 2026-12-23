import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Label above a card field. The hint is the example, not the label.
class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.label,
    required this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
    this.maxLines = 1,
    this.maxLength,
    this.autofill,
    super.key,
  });

  final String label;
  final String hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final int? maxLength;

  /// What the phone's password manager fills in here.
  final String? autofill;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            onChanged: onChanged,
            minLines: 1,
            maxLines: maxLines,
            maxLength: maxLength,
            autofillHints: autofill == null ? null : [autofill!],
            style: const TextStyle(color: AppColors.paper, fontSize: 16),
            cursorColor: AppColors.lime,
            // The limit holds without a counter under the field.
            decoration: InputDecoration(hintText: hint, counterText: ''),
          ),
        ),
      ],
    );
  }
}
