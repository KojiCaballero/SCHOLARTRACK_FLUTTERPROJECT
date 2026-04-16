import 'package:flutter/material.dart';
import '../constants/colors.dart';

class InputField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String placeholder;
  final IconData prefixIcon;
  final bool obscure;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final TextInputType keyboardType;

  const InputField({
    super.key,
    required this.label,
    required this.controller,
    required this.placeholder,
    required this.prefixIcon,
    this.obscure = false,
    this.suffixIcon,
    this.onSuffixTap,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kText, letterSpacing: 0.4)),
        const SizedBox(height: 7),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14, color: kText),
          decoration: InputDecoration(
            filled: true, fillColor: kCream,
            hintText: placeholder,
            hintStyle: const TextStyle(color: kMuted),
            prefixIcon: Icon(prefixIcon, size: 17, color: kMuted),
            suffixIcon: suffixIcon != null
                ? IconButton(icon: Icon(suffixIcon, size: 17, color: kMuted), onPressed: onSuffixTap, splashRadius: 16)
                : null,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kBorder, width: 1.5)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kBorder, width: 1.5)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: kNavy, width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          ),
        ),
      ],
    );
  }
}