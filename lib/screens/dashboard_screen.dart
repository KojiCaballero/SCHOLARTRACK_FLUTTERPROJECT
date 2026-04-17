import 'package:flutter/material.dart';

import '../constants/colors.dart';
import '../models/announcement_item.dart';
import '../models/scholarship_application.dart';
import '../models/scholarship_item.dart';
import '../services/scholarship_repository.dart';
import '../widgets/app_shell.dart';
import 'application_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  final String userEmail;
  const DashboardScreen({super.key, required this.userEmail});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ScholarshipRepository _repository = ScholarshipRepository();
  String _statusFilter = 'All';
  String _scholarshipFilter = 'All Scholarships';
  late Future<_DashboardData> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadData();
  }

  Future<_DashboardData> _loadData() async {
    final applications = await _repository.fetchApplications();
    final scholarships = await _repository.fetchScholarships();
    final announcements = await _repository.fetchAnnouncements();
    return _DashboardData(
      applications: applications,
      scholarships: scholarships,
      announcements: announcements,
    );
  }

  void _refresh() {
    setState(() {
      _future = _loadData();
    });
  }

  List<ScholarshipApplication> _applyFilters(List<ScholarshipApplication> items) {
    return items.where((app) {
      final statusOk = _statusFilter == 'All' || app.status == _statusFilter;
      final scholarshipOk = _scholarshipFilter == 'All Scholarships' || app.scholarshipName == _scholarshipFilter;
      return statusOk && scholarshipOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      userEmail: widget.userEmail,
      currentIndex: 0,
      onRefreshRequested: _refresh,
      child: FutureBuilder<_DashboardData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text('Unable to load dashboard data: ${snapshot.error}', style: const TextStyle(color: kMuted)),
              ),
            );
          }

          final data = snapshot.data;
          if (data == null) {
            return const Center(child: Text('No data available.', style: TextStyle(color: kMuted)));
          }

          final filtered = _applyFilters(data.applications);
          final pending = data.applications.where((a) => a.status == 'Pending').length;
          final approved = data.applications.where((a) => a.status == 'Approved').length;
          final reviewing = data.applications.where((a) => a.status == 'Under Review').length;
          final rejected = data.applications.where((a) => a.status == 'Rejected').length;

          final scholarshipNames = data.scholarships.map((s) => s.title).toList();
          final scholarshipFilterItems = ['All Scholarships', ...scholarshipNames];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Dashboard',
                              style: TextStyle(fontSize: 28, color: kNavy, fontWeight: FontWeight.w700)),
                          SizedBox(height: 4),
                          Text('Manage and review all scholarship applications.',
                              style: TextStyle(fontSize: 15, color: kMuted)),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _refresh,
                      icon: const Icon(Icons.refresh, size: 18),
                      label: const Text('Refresh'),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                Row(
                  children: [
                    _StatCard(label: 'Total Applications', value: '${data.applications.length}', icon: Icons.folder_open, color: kNavy),
                    const SizedBox(width: 16),
                    _StatCard(label: 'Pending', value: '$pending', icon: Icons.hourglass_empty, color: const Color(0xFFC9972B)),
                    const SizedBox(width: 16),
                    _StatCard(label: 'Approved', value: '$approved', icon: Icons.check_circle_outline, color: const Color(0xFF16A34A)),
                    const SizedBox(width: 16),
                    _StatCard(label: 'Under Review', value: '$reviewing', icon: Icons.manage_search, color: const Color(0xFF2563EB)),
                    const SizedBox(width: 16),
                    _StatCard(label: 'Rejected', value: '$rejected', icon: Icons.cancel_outlined, color: const Color(0xFFDC2626)),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _FilterCard(
                        title: 'Status',
                        value: _statusFilter,
                        options: const ['All', 'Pending', 'Approved', 'Under Review', 'Rejected'],
                        onChanged: (value) => setState(() => _statusFilter = value),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _FilterCard(
                        title: 'Scholarship',
                        value: _scholarshipFilter,
                        options: scholarshipFilterItems,
                        onChanged: (value) => setState(() => _scholarshipFilter = value),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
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
                            Text('${filtered.length} results', style: const TextStyle(fontSize: 12, color: kMuted)),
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
                      if (filtered.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(child: Text('No applications match the current filters.', style: TextStyle(color: kMuted))),
                        )
                      else
                        ...filtered.map((app) => _AppRow(
                              app: app,
                              onTap: () async {
                                final shouldRefresh = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ApplicationDetailScreen(
                                      application: app,
                                      userEmail: widget.userEmail,
                                    ),
                                  ),
                                );

                                if (shouldRefresh == true && mounted) {
                                  _refresh();
                                }
                              },
                            )),
                      const SizedBox(height: 8),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: kWhite,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 20, offset: const Offset(0, 4))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text('Scholarships Managed',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kNavy)),
                                const Spacer(),
                                Text('${data.scholarships.length} total', style: const TextStyle(fontSize: 12, color: kMuted)),
                              ],
                            ),
                            const SizedBox(height: 16),
                            if (data.scholarships.isEmpty)
                              const Text('No scholarship records available.', style: TextStyle(color: kMuted))
                            else
                              ...data.scholarships.map((scholarship) => _ScholarshipRow(
                                    scholarship: scholarship,
                                    onTap: () => setState(() => _scholarshipFilter = scholarship.title),
                                  )),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: kWhite,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 20, offset: const Offset(0, 4))],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Announcements',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kNavy)),
                            const SizedBox(height: 16),
                            if (data.announcements.isEmpty)
                              const Text('No announcements yet.', style: TextStyle(color: kMuted))
                            else
                              ...data.announcements.take(4).map(
                                    (announcement) => Padding(
                                      padding: const EdgeInsets.only(bottom: 14),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(announcement.title,
                                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kText)),
                                          const SizedBox(height: 4),
                                          Text(
                                            announcement.body,
                                            style: const TextStyle(fontSize: 12, color: kMuted, height: 1.45),
                                            maxLines: 3,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DashboardData {
  final List<ScholarshipApplication> applications;
  final List<ScholarshipItem> scholarships;
  final List<AnnouncementItem> announcements;

  const _DashboardData({
    required this.applications,
    required this.scholarships,
    required this.announcements,
  });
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
              width: 44,
              height: 44,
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

class _FilterCard extends StatelessWidget {
  final String title;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;

  const _FilterCard({required this.title, required this.value, required this.options, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 12, color: kMuted, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            value: options.contains(value) ? value : options.first,
            items: options.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
            onChanged: (selected) {
              if (selected != null) onChanged(selected);
            },
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
        ],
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
      case 'Approved':
        return const Color(0xFF16A34A);
      case 'Pending':
        return const Color(0xFFC9972B);
      case 'Under Review':
        return const Color(0xFF2563EB);
      case 'Rejected':
        return const Color(0xFFDC2626);
      default:
        return kMuted;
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
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: kNavy,
                    radius: 16,
                    child: Text(app.studentName.isNotEmpty ? app.studentName[0] : '?',
                        style: const TextStyle(color: kWhite, fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(app.studentName,
                            style: const TextStyle(fontSize: 13, color: kText, fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis),
                        Text(app.studentId, style: const TextStyle(fontSize: 11, color: kMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
                flex: 3,
                child: Text(app.scholarshipName,
                    style: const TextStyle(fontSize: 13, color: kText), overflow: TextOverflow.ellipsis)),
            Expanded(
                flex: 2,
                child: Text(app.scholarshipType,
                    style: const TextStyle(fontSize: 13, color: kMuted), overflow: TextOverflow.ellipsis)),
            Expanded(
                flex: 2,
                child: Text(app.submittedDateLabel,
                    style: const TextStyle(fontSize: 13, color: kMuted), overflow: TextOverflow.ellipsis)),
            Expanded(
              flex: 2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(app.status,
                    style: TextStyle(fontSize: 11, color: _statusColor, fontWeight: FontWeight.w600)),
              ),
            ),
            SizedBox(
              width: 60,
              child: TextButton(
                onPressed: onTap,
                style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero),
                child: const Text('View', style: TextStyle(fontSize: 12, color: kNavy, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScholarshipRow extends StatelessWidget {
  final ScholarshipItem scholarship;
  final VoidCallback onTap;
  const _ScholarshipRow({required this.scholarship, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = scholarship.isOpen ? const Color(0xFF16A34A) : const Color(0xFFDC2626);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.black.withOpacity(0.03)),
          ),
          child: Row(
            children: [
              Container(width: 10, height: 10, decoration: BoxDecoration(color: accent, shape: BoxShape.circle)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(scholarship.title,
                        style: const TextStyle(fontSize: 13, color: kText, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text('${scholarship.applicantCount} applicant${scholarship.applicantCount == 1 ? '' : 's'}',
                        style: const TextStyle(fontSize: 12, color: kMuted)),
                  ],
                ),
              ),
              Text(scholarship.isOpen ? 'Open' : 'Closed',
                  style: TextStyle(fontSize: 12, color: accent, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}