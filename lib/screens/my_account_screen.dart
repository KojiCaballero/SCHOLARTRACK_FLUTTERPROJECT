import 'package:flutter/material.dart';

import '../constants/colors.dart';
import '../models/announcement_item.dart';
import '../models/scholarship_application.dart';
import '../models/scholarship_item.dart';
import '../services/scholarship_repository.dart';
import '../widgets/app_shell.dart';

class MyAccountScreen extends StatefulWidget {
  final String userEmail;
  const MyAccountScreen({super.key, required this.userEmail});

  @override
  State<MyAccountScreen> createState() => _MyAccountScreenState();
}

class _MyAccountScreenState extends State<MyAccountScreen> {
  final ScholarshipRepository _repository = ScholarshipRepository();
  late Future<_AccountData> _future;

  @override
  void initState() {
    super.initState();
    _future = _loadData();
  }

  Future<_AccountData> _loadData() async {
    final applications = await _repository.fetchApplications();
    final scholarships = await _repository.fetchScholarships();
    final announcements = await _repository.fetchAnnouncements();
    return _AccountData(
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

  Future<void> _createAnnouncement() async {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Post announcement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bodyController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Body'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Post'),
          ),
        ],
      ),
    );

    if (result != true) {
      titleController.dispose();
      bodyController.dispose();
      return;
    }

    try {
      await _repository.createAnnouncement(
        title: titleController.text.trim(),
        body: bodyController.text.trim(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Announcement posted.')),
      );
      _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to post announcement: $error')),
      );
    } finally {
      titleController.dispose();
      bodyController.dispose();
    }
  }

  Future<void> _deleteAnnouncement(String id) async {
    try {
      await _repository.deleteAnnouncement(id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Announcement deleted.')),
      );
      _refresh();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      userEmail: widget.userEmail,
      currentIndex: 1,
      onRefreshRequested: _refresh,
      child: FutureBuilder<_AccountData>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Unable to load account data: ${snapshot.error}', style: const TextStyle(color: kMuted)),
            );
          }

          final data = snapshot.data;
          if (data == null) {
            return const Center(child: Text('No account data available.', style: TextStyle(color: kMuted)));
          }

          final approvedCount = data.applications.where((a) => a.status == 'Approved').length;
          final pendingCount = data.applications.where((a) => a.status == 'Pending').length;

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
                          Text('My Account',
                              style: TextStyle(fontSize: 28, color: kNavy, fontWeight: FontWeight.w700)),
                          SizedBox(height: 4),
                          Text('Your admin profile and activity summary.',
                              style: TextStyle(fontSize: 15, color: kMuted)),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: _createAnnouncement,
                      icon: const Icon(Icons.campaign, size: 18),
                      label: const Text('Post Announcement'),
                    ),
                  ],
                ),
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
                              width: 90,
                              height: 90,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [kNavy, Color(0xFF1A3A6E)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: kNavy.withOpacity(0.25), blurRadius: 16, offset: const Offset(0, 6))],
                              ),
                              child: const Center(
                                child: Text(
                                  'A',
                                  style: TextStyle(fontSize: 28, color: kWhite, fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Scholarship Admin',
                              style: TextStyle(fontSize: 20, color: kNavy, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 4),
                            Text(widget.userEmail, style: const TextStyle(fontSize: 13, color: kMuted)),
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
                            _ProfileRow(icon: Icons.badge_outlined, label: 'Role', value: 'Administrator'),
                            _ProfileRow(icon: Icons.email_outlined, label: 'Email', value: widget.userEmail),
                            const _ProfileRow(icon: Icons.verified_outlined, label: 'Access Level', value: 'Full control'),
                            _ProfileRow(icon: Icons.calendar_today_outlined, label: 'Managed Scholarships', value: '${data.scholarships.length}'),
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
                              _SummaryCard(label: 'Total Applications', value: '${data.applications.length}', icon: Icons.folder_open, color: kNavy),
                              const SizedBox(width: 16),
                              _SummaryCard(label: 'Approved', value: '$approvedCount', icon: Icons.check_circle_outline, color: const Color(0xFF16A34A)),
                              const SizedBox(width: 16),
                              _SummaryCard(label: 'Pending', value: '$pendingCount', icon: Icons.hourglass_empty, color: kGold),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Text('Recent Activity',
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kNavy)),
                                    const Spacer(),
                                    Text('${data.announcements.length} announcements', style: const TextStyle(fontSize: 12, color: kMuted)),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                if (data.announcements.isEmpty)
                                  const Text('No announcements yet.', style: TextStyle(color: kMuted))
                                else
                                  ...data.announcements.take(5).map(
                                        (announcement) => _AnnouncementRow(
                                          announcement: announcement,
                                          onDelete: () => _deleteAnnouncement(announcement.id),
                                        ),
                                      ),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Scholarships Managed',
                                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kNavy)),
                                const SizedBox(height: 16),
                                if (data.scholarships.isEmpty)
                                  const Text('No scholarship records available.', style: TextStyle(color: kMuted))
                                else
                                  ...data.scholarships.map((scholarship) => _ScholarshipRow(
                                        scholarship: scholarship,
                                        count: data.applications.where((app) => app.scholarshipName == scholarship.title).length,
                                        onTap: () {},
                                      )),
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
          );
        },
      ),
    );
  }
}

class _AccountData {
  final List<ScholarshipApplication> applications;
  final List<ScholarshipItem> scholarships;
  final List<AnnouncementItem> announcements;

  const _AccountData({
    required this.applications,
    required this.scholarships,
    required this.announcements,
  });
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
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 11, color: kMuted)),
                Text(value, style: const TextStyle(fontSize: 13, color: kText, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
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

class _AnnouncementRow extends StatelessWidget {
  final AnnouncementItem announcement;
  final VoidCallback onDelete;
  const _AnnouncementRow({required this.announcement, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.campaign_outlined, size: 16, color: kGold),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(announcement.title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: kText)),
                const SizedBox(height: 4),
                Text(announcement.body,
                    style: const TextStyle(fontSize: 12, color: kMuted, height: 1.45),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline, size: 18, color: kMuted),
          ),
        ],
      ),
    );
  }
}

class _ScholarshipRow extends StatelessWidget {
  final ScholarshipItem scholarship;
  final int count;
  final VoidCallback onTap;
  const _ScholarshipRow({required this.scholarship, required this.count, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: [
            Container(width: 10, height: 10, decoration: BoxDecoration(color: kGold, shape: BoxShape.circle)),
            const SizedBox(width: 10),
            Expanded(child: Text(scholarship.title, style: const TextStyle(fontSize: 13, color: kText))),
            Text('$count applicant${count == 1 ? '' : 's'}',
                style: const TextStyle(fontSize: 12, color: kMuted, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
