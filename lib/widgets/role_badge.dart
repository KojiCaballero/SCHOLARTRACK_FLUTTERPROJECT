import 'package:flutter/material.dart';
import '../constants/colors.dart';

class RoleBadge extends StatefulWidget {
  const RoleBadge({super.key});
  @override
  State<RoleBadge> createState() => _RoleBadgeState();
}

class _RoleBadgeState extends State<RoleBadge> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
    _glow = Tween<double>(begin: 0, end: 5).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3DC),
        border: Border.all(color: kGold.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _glow,
            builder: (_, __) => Container(
              width: 7, height: 7,
              decoration: BoxDecoration(
                color: kGold, shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: kGold.withOpacity(0.5), blurRadius: _glow.value, spreadRadius: _glow.value * 0.4)],
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Text('ADMIN PORTAL', style: TextStyle(fontSize: 11, color: kGold, fontWeight: FontWeight.w600, letterSpacing: 1.0)),
        ],
      ),
    );
  }
}