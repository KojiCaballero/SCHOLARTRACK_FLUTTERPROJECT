import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../screens/dashboard_screen.dart';
import '../screens/my_account_screen.dart';
import '../screens/login_screen.dart';
import '../services/admin_auth_service.dart';

class AppShell extends StatelessWidget {
  final Widget child;
  final String userEmail;
  final int currentIndex;
  final VoidCallback? onRefreshRequested;

  const AppShell({super.key, required this.child, required this.userEmail, required this.currentIndex, this.onRefreshRequested});

  void _navigate(BuildContext context, int index) {
    if (index == currentIndex) return;
    if (index == 0) {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => DashboardScreen(userEmail: userEmail)));
    } else if (index == 1) {
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => MyAccountScreen(userEmail: userEmail)));
    }
  }

  void _logout(BuildContext context) {
    AdminAuthService().signOut().then((_) {
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCream,
      body: Row(
        children: [
          Container(
            width: 220,
            color: kNavy,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
                  child: Row(
                    children: [
                      Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [kGold, kGoldLt]),
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(Icons.layers_rounded, color: kNavy, size: 20),
                      ),
                      const SizedBox(width: 10),
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(fontSize: 18, color: kWhite, fontWeight: FontWeight.w500),
                          children: [
                            TextSpan(text: 'Scholar'),
                            TextSpan(text: 'Track', style: TextStyle(color: kGoldLt)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text('MENU', style: TextStyle(fontSize: 10, color: Color(0x66FFFFFF), letterSpacing: 1.5)),
                ),
                const SizedBox(height: 8),
                _NavItem(icon: Icons.dashboard_outlined, label: 'Dashboard', selected: currentIndex == 0, onTap: () => _navigate(context, 0)),
                _NavItem(icon: Icons.person_outline, label: 'My Account', selected: currentIndex == 1, onTap: () => _navigate(context, 1)),
                if (onRefreshRequested != null)
                  _NavItem(icon: Icons.refresh_outlined, label: 'Refresh', selected: false, onTap: onRefreshRequested!),
                const Spacer(),
                Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.07),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16, backgroundColor: kGold,
                        child: Text(
                          userEmail == 'guest@scholartrack.com' ? 'G' : 'K',
                          style: const TextStyle(fontSize: 13, color: kNavy, fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            userEmail == 'guest@scholartrack.com' ? 'Guest User' : 'Koji M. Caballero',
                            style: const TextStyle(fontSize: 12, color: kWhite, fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Text('Admin', style: TextStyle(fontSize: 11, color: Color(0x80FFFFFF))),
                        ],
                      )),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => _logout(context),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.07),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.logout, size: 16, color: Color(0x99FFFFFF)),
                        SizedBox(width: 10),
                        Text('Logout', style: TextStyle(fontSize: 13, color: Color(0x99FFFFFF))),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? kGold.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: selected ? Border.all(color: kGold.withOpacity(0.3)) : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: selected ? kGoldLt : const Color(0x80FFFFFF)),
            const SizedBox(width: 10),
            Text(label, style: TextStyle(fontSize: 13, color: selected ? kWhite : const Color(0x80FFFFFF), fontWeight: selected ? FontWeight.w600 : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}