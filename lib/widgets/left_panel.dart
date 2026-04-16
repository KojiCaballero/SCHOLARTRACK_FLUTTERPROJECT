  import 'package:flutter/material.dart';
import '../constants/colors.dart';

class LeftPanel extends StatelessWidget {
  const LeftPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(64),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [kGold, kGoldLt]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.layers_rounded, color: kNavy, size: 24),
              ),
              const SizedBox(width: 14),
              RichText(
                text: const TextSpan(
                  style: TextStyle(fontSize: 24, color: kWhite),
                  children: [
                    TextSpan(text: 'Scholar'),
                    TextSpan(text: 'Track', style: TextStyle(color: kGoldLt)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 56),
          RichText(
            text: const TextSpan(
              style: TextStyle(fontSize: 48, color: kWhite, height: 1.15),
              children: [
                TextSpan(text: 'Manage '),
                TextSpan(text: 'every', style: TextStyle(color: kGoldLt, fontStyle: FontStyle.italic)),
                TextSpan(text: '\nscholarship,\nin one place.'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'The admin portal for the University Scholarship Office. '
            'Review applications, update statuses, post announcements, '
            'and keep students informed.',
            style: TextStyle(color: Color(0x99FFFFFF), fontSize: 16, height: 1.7),
          ),
          const SizedBox(height: 48),
          const Row(
            children: [
              _StatBox(value: '240+', label: 'Active Grants'),
              SizedBox(width: 16),
              _StatBox(value: '1,800', label: 'Applicants'),
              SizedBox(width: 16),
              _StatBox(value: '98%', label: 'On-time Review'),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(fontSize: 26, color: kGoldLt, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(label.toUpperCase(), style: const TextStyle(fontSize: 11, color: Color(0x80FFFFFF), letterSpacing: 1.2)),
        ],
      ),
    );
  }
}