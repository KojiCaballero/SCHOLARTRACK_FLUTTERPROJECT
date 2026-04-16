import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/app_data.dart';
import '../widgets/app_shell.dart';

class MyAccountScreen extends StatelessWidget {
  final String userEmail;
  const MyAccountScreen({super.key, required this.userEmail});

  @override
  Widget build(BuildContext context) {
    final isGuest = userEmail == 'guest@scholartrack.com';

    return AppShell(
      userEmail: userEmail,
      currentIndex: 1,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Account',
                style: TextStyle(fontSize: 28, color: kNavy, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            const Text('Your admin profile and activity summary.',
                style: TextStyle(fontSize: 15, color: kMuted)),
            const SizedBox(height: 28),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: kWhite,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 20, offset: const Offset(0, 4))],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 90, height: 90,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [kNavy, Color(0xFF1A3A6E)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: kNavy.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6))],
                          ),
                          child: Center(
                            child: Text(
                              isGuest ? 'G' : 'KMC',
                              style: const TextStyle(fontSize: 28, color: kWhite, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isGuest ? 'Guest User' : 'Koji Morioka Caballero',
                          style: const TextStyle(fontSize: 20, color: kNavy, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(userEmail, style: const TextStyle(fontSize: 13, color: kMuted)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF3DC),
                            border: Border.all(color: kGold.withOpacity(0.3)),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text('Admin • Scholarship Office',
                              style: TextStyle(fontSize: 12, color: kGold, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(height: 24),
                        const Divider(color: kBorder),
                        const SizedBox(height: 16),
                        if (!isGuest) ...[
                          const _ProfileRow(icon: Icons.badge_outlined, label: 'Full Name', value: 'Koji Morioka Caballero'),
                          const _ProfileRow(icon: Icons.email_outlined, label: 'Email', value: 'kmcaballero@addu.edu.ph'),
                          const _ProfileRow(icon: Icons.school_outlined, label: 'University', value: 'Ateneo de Davao University'),
                          const _ProfileRow(icon: Icons.business_outlined, label: 'Office', value: 'Office of Scholarships & Aid'),
                          const _ProfileRow(icon: Icons.location_on_outlined, label: 'Campus', value: 'Jacinto St., Davao City'),
                          const _ProfileRow(icon: Icons.calendar_today_outlined, label: 'Member Since', value: 'August 2024'),
                        ] else ...[
                          const _ProfileRow(icon: Icons.badge_outlined, label: 'Full Name', value: 'Guest User'),
                          const _ProfileRow(icon: Icons.email_outlined, label: 'Email', value: 'guest@scholartrack.com'),
                          const _ProfileRow(icon: Icons.info_outline, label: 'Access Level', value: 'Read-only'),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 20),

                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          _SummaryCard(label: 'Total Applications', value: '${sampleApplications.length}', icon: Icons.folder_open, color: kNavy),
                          const SizedBox(width: 16),
                          _SummaryCard(label: 'Approved This Month', value: '${sampleApplications.where((a) => a.status == 'Approved').length}', icon: Icons.check_circle_outline, color: const Color(0xFF16A34A)),
                          const SizedBox(width: 16),
                          _SummaryCard(label: 'Pending Review', value: '${sampleApplications.where((a) => a.status == 'Pending').length}', icon: Icons.hourglass_empty, color: kGold),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: kWhite,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 20, offset: const Offset(0, 4))],
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Recent Activity',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kNavy)),
                            SizedBox(height: 16),
                            _ActivityRow(icon: Icons.check_circle, color: Color(0xFF16A34A), text: 'Approved application from Juan Dela Cruz', time: '2 hours ago'),
                            _ActivityRow(icon: Icons.check_circle, color: Color(0xFF16A34A), text: 'Approved application from Miguel Torres', time: '5 hours ago'),
                            _ActivityRow(icon: Icons.manage_search, color: Color(0xFF2563EB), text: 'Moved Lucia Fernandez to Under Review', time: 'Yesterday'),
                            _ActivityRow(icon: Icons.cancel, color: Color(0xFFDC2626), text: 'Rejected application from Ramon Villanueva', time: 'Yesterday'),
                            _ActivityRow(icon: Icons.login, color: kNavy, text: 'Logged in to admin portal', time: 'Just now'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: kWhite,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 20, offset: const Offset(0, 4))],
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Scholarships Managed',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kNavy)),
                            SizedBox(height: 16),
                            _ScholarshipRow('Academic Excellence Grant', 2, Color(0xFF2563EB)),
                            _ScholarshipRow('Financial Aid Scholarship', 2, Color(0xFF16A34A)),
                            _ScholarshipRow('Leadership Award', 1, kGold),
                            _ScholarshipRow('STEM Scholarship', 1, Color(0xFF7C3AED)),
                            _ScholarshipRow('Community Service Grant', 1, Color(0xFFEA580C)),
                            _ScholarshipRow('Arts and Design Scholarship', 1, Color(0xFFDB2777)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ProfileRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 16, color: kMuted),
          const SizedBox(width: 10),
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: kMuted)),
              Text(value, style: const TextStyle(fontSize: 13, color: kText, fontWeight: FontWeight.w500)),
            ],
          )),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _SummaryCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 10),
            Text(value, style: TextStyle(fontSize: 26, color: color, fontWeight: FontWeight.w700)),
            Text(label, style: const TextStyle(fontSize: 12, color: kMuted)),
          ],
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final String time;
  const _ActivityRow({required this.icon, required this.color, required this.text, required this.time});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13, color: kText))),
          Text(time, style: const TextStyle(fontSize: 11, color: kMuted)),
        ],
      ),
    );
  }
}

class _ScholarshipRow extends StatelessWidget {
  final String name;
  final int count;
  final Color color;
  const _ScholarshipRow(this.name, this.count, this.color);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 10),
          Expanded(child: Text(name, style: const TextStyle(fontSize: 13, color: kText))),
          Text('$count applicant${count > 1 ? 's' : ''}',
              style: const TextStyle(fontSize: 12, color: kMuted, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}