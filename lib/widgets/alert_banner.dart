import 'package:flutter/material.dart';

class AlertBanner extends StatelessWidget {
  final String message;
  final bool isSuccess;
  const AlertBanner({super.key, required this.message, required this.isSuccess});

  @override
  Widget build(BuildContext context) {
    final bg     = isSuccess ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2);
    final border = isSuccess ? const Color(0xFFBBF7D0) : const Color(0xFFFECACA);
    final fg     = isSuccess ? const Color(0xFF166534) : const Color(0xFFB91C1C);
    final icon   = isSuccess ? Icons.check_circle_outline : Icons.info_outline;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(color: bg, border: Border.all(color: border), borderRadius: BorderRadius.circular(9)),
      child: Row(
        children: [
          Icon(icon, size: 15, color: fg),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: TextStyle(fontSize: 13, color: fg))),
        ],
      ),
    );
  }
}