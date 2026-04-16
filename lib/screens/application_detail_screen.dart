import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/app_data.dart';
import '../widgets/app_shell.dart';

class ApplicationDetailScreen extends StatefulWidget {
  final ScholarshipApplication application;
  final String userEmail;
  const ApplicationDetailScreen({super.key, required this.application, required this.userEmail});

  @override
  State<ApplicationDetailScreen> createState() => _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState extends State<ApplicationDetailScreen> {
  late String _currentStatus;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.application.status;
  }

  Color get _statusColor {
    switch (_currentStatus) {
      case 'Approved':     return const Color(0xFF16A34A);
      case 'Pending':      return const Color(0xFFC9972B);
      case 'Under Review': return const Color(0xFF2563EB);
      case 'Rejected':     return const Color(0xFFDC2626);
      default:             return kMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.application;

    return AppShell(
      userEmail: widget.userEmail,
      currentIndex: 0,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back_ios, size: 18, color: kNavy),
                  style: IconButton.styleFrom(
                    backgroundColor: kWhite,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 12),
                const Text('Application Details',
                    style: TextStyle(fontSize: 24, color: kNavy, fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 24),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    children: [
                      _Card(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 30, backgroundColor: kNavy,
                                child: Text(app.studentName[0],
                                    style: const TextStyle(fontSize: 22, color: kWhite, fontWeight: FontWeight.w600)),
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(app.studentName,
                                      style: const TextStyle(fontSize: 18, color: kNavy, fontWeight: FontWeight.w600)),
                                  Text(app.studentEmail,
                                      style: const TextStyle(fontSize: 13, color: kMuted)),
                                ],
                              ),
                            ],
                          ),
                          const Divider(height: 28, color: kBorder),
                          _InfoRow('Student ID', app.studentId),
                          _InfoRow('Course', app.course),
                          _InfoRow('Year Level', app.yearLevel),
                        ],
                      )),
                      const SizedBox(height: 16),
                      _Card(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Scholarship Details',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kNavy)),
                          const SizedBox(height: 16),
                          _InfoRow('Scholarship', app.scholarshipName),
                          _InfoRow('Type', app.scholarshipType),
                          _InfoRow('Amount', app.amount),
                          _InfoRow('Date Submitted', app.submittedDate),
                          _InfoRow('Application ID', app.id),
                        ],
                      )),
                      const SizedBox(height: 16),
                      _Card(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Admin Notes',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kNavy)),
                          const SizedBox(height: 12),
                          Text(app.notes,
                              style: const TextStyle(fontSize: 14, color: kText, height: 1.6)),
                        ],
                      )),
                    ],
                  ),
                ),
                const SizedBox(width: 20),

                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      _Card(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Application Status',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kNavy)),
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: _statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(_currentStatus,
                                  style: TextStyle(fontSize: 15, color: _statusColor, fontWeight: FontWeight.w700)),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text('Update Status',
                              style: TextStyle(fontSize: 13, color: kMuted, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 10),
                          ...['Pending', 'Under Review', 'Approved', 'Rejected'].map((s) =>
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: SizedBox(
                                width: double.infinity,
                                child: OutlinedButton(
                                  onPressed: () => setState(() => _currentStatus = s),
                                  style: OutlinedButton.styleFrom(
                                    backgroundColor: _currentStatus == s ? kNavy : kWhite,
                                    foregroundColor: _currentStatus == s ? kWhite : kNavy,
                                    side: BorderSide(color: _currentStatus == s ? kNavy : kBorder),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    padding: const EdgeInsets.symmetric(vertical: 10),
                                  ),
                                  child: Text(s, style: const TextStyle(fontSize: 13)),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )),
                      const SizedBox(height: 16),
                      _Card(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Requirements',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kNavy)),
                          const SizedBox(height: 12),
                          ...app.requirements.map((r) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 16),
                                const SizedBox(width: 8),
                                Expanded(child: Text(r, style: const TextStyle(fontSize: 13, color: kText))),
                              ],
                            ),
                          )),
                        ],
                      )),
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

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 120,
              child: Text(label, style: const TextStyle(fontSize: 13, color: kMuted, fontWeight: FontWeight.w500))),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 13, color: kText, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}