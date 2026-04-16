import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/app_data.dart';
import '../widgets/app_shell.dart';
import 'application_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String userEmail;
  const DashboardScreen({super.key, required this.userEmail});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _filter = 'All';
  final List<String> _filters = ['All', 'Pending', 'Approved', 'Under Review', 'Rejected'];

  List<ScholarshipApplication> get _filtered => _filter == 'All'
      ? sampleApplications
      : sampleApplications.where((a) => a.status == _filter).toList();

  int get _pending   => sampleApplications.where((a) => a.status == 'Pending').length;
  int get _approved  => sampleApplications.where((a) => a.status == 'Approved').length;
  int get _reviewing => sampleApplications.where((a) => a.status == 'Under Review').length;
  int get _rejected  => sampleApplications.where((a) => a.status == 'Rejected').length;

  @override
  Widget build(BuildContext context) {
    return AppShell(
      userEmail: widget.userEmail,
      currentIndex: 0,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Dashboard',
                style: TextStyle(fontSize: 28, color: kNavy, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            const Text('Manage and review all scholarship applications.',
                style: TextStyle(fontSize: 15, color: kMuted)),
            const SizedBox(height: 28),

            Row(
              children: [
                _StatCard(label: 'Total Applications', value: '${sampleApplications.length}', icon: Icons.folder_open, color: kNavy),
                const SizedBox(width: 16),
                _StatCard(label: 'Pending', value: '$_pending', icon: Icons.hourglass_empty, color: const Color(0xFFC9972B)),
                const SizedBox(width: 16),
                _StatCard(label: 'Approved', value: '$_approved', icon: Icons.check_circle_outline, color: const Color(0xFF16A34A)),
                const SizedBox(width: 16),
                _StatCard(label: 'Under Review', value: '$_reviewing', icon: Icons.manage_search, color: const Color(0xFF2563EB)),
                const SizedBox(width: 16),
                _StatCard(label: 'Rejected', value: '$_rejected', icon: Icons.cancel_outlined, color: const Color(0xFFDC2626)),
              ],
            ),
            const SizedBox(height: 32),

            Container(
              decoration: BoxDecoration(
                color: kWhite,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 24, offset: const Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    child: Row(
                      children: [
                        const Text('Applications',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: kNavy)),
                        const Spacer(),
                        ..._filters.map((f) => Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(f, style: TextStyle(
                              fontSize: 12,
                              color: _filter == f ? kWhite : kMuted,
                              fontWeight: FontWeight.w500,
                            )),
                            selected: _filter == f,
                            selectedColor: kNavy,
                            backgroundColor: kCream,
                            onSelected: (_) => setState(() => _filter = f),
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                          ),
                        )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    color: const Color(0xFFF8F9FC),
                    child: const Row(
                      children: [
                        Expanded(flex: 3, child: _TableHeader('Student')),
                        Expanded(flex: 3, child: _TableHeader('Scholarship')),
                        Expanded(flex: 2, child: _TableHeader('Type')),
                        Expanded(flex: 2, child: _TableHeader('Submitted')),
                        Expanded(flex: 2, child: _TableHeader('Status')),
                        SizedBox(width: 60, child: _TableHeader('Action')),
                      ],
                    ),
                  ),

                  ..._filtered.map((app) => _AppRow(
                    app: app,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ApplicationDetailScreen(
                          application: app,
                          userEmail: widget.userEmail,
                        ),
                      ),
                    ),
                  )),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: kWhite,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: TextStyle(fontSize: 24, color: color, fontWeight: FontWeight.w700)),
                Text(label, style: const TextStyle(fontSize: 12, color: kMuted)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _TableHeader extends StatelessWidget {
  final String text;
  const _TableHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kMuted, letterSpacing: 0.5));
  }
}

class _AppRow extends StatelessWidget {
  final ScholarshipApplication app;
  final VoidCallback onTap;
  const _AppRow({required this.app, required this.onTap});

  Color get _statusColor {
    switch (app.status) {
      case 'Approved':     return const Color(0xFF16A34A);
      case 'Pending':      return const Color(0xFFC9972B);
      case 'Under Review': return const Color(0xFF2563EB);
      case 'Rejected':     return const Color(0xFFDC2626);
      default:             return kMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Color(0x0F0B1D3A))),
        ),
        child: Row(
          children: [
            Expanded(flex: 3, child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: kNavy,
                  radius: 16,
                  child: Text(app.studentName[0],
                      style: const TextStyle(color: kWhite, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 10),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(app.studentName,
                        style: const TextStyle(fontSize: 13, color: kText, fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis),
                    Text(app.studentId, style: const TextStyle(fontSize: 11, color: kMuted)),
                  ],
                )),
              ],
            )),
            Expanded(flex: 3, child: Text(app.scholarshipName,
                style: const TextStyle(fontSize: 13, color: kText), overflow: TextOverflow.ellipsis)),
            Expanded(flex: 2, child: Text(app.scholarshipType,
                style: const TextStyle(fontSize: 13, color: kMuted), overflow: TextOverflow.ellipsis)),
            Expanded(flex: 2, child: Text(app.submittedDate,
                style: const TextStyle(fontSize: 13, color: kMuted), overflow: TextOverflow.ellipsis)),
            Expanded(flex: 2, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(app.status,
                  style: TextStyle(fontSize: 11, color: _statusColor, fontWeight: FontWeight.w600)),
            )),
            SizedBox(width: 60, child: TextButton(
              onPressed: onTap,
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
              child: const Text('View', style: TextStyle(fontSize: 12, color: kNavy, fontWeight: FontWeight.w600)),
            )),
          ],
        ),
      ),
    );
  }
}