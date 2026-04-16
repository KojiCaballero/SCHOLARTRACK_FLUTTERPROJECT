import 'package:flutter/material.dart';
import '../constants/colors.dart';

class SubmitButton extends StatelessWidget {
  final bool loading;
  final VoidCallback onPressed;
  const SubmitButton({super.key, required this.loading, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity, height: 50,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [kNavy, Color(0xFF1A3A6E)]),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: kNavy.withOpacity(0.35), blurRadius: 20, offset: const Offset(0, 6))],
        ),
        child: ElevatedButton(
          onPressed: loading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent, shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: loading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: kWhite, strokeWidth: 2))
              : const Text('Sign In as Admin', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kWhite, letterSpacing: 0.3)),
        ),
      ),
    );
  }
}