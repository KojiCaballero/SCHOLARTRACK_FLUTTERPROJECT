import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/colors.dart';
import '../models/scholarship_application.dart';
import '../services/notification_service.dart';
import '../services/scholarship_repository.dart';
import '../widgets/app_shell.dart';

class ApplicationDetailScreen extends StatefulWidget {
  final ScholarshipApplication application;
  final String userEmail;
  const ApplicationDetailScreen({super.key, required this.application, required this.userEmail});

  @override
  State<ApplicationDetailScreen> createState() => _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState extends State<ApplicationDetailScreen> {
  final ScholarshipRepository _repository = ScholarshipRepository();
  final NotificationService _notificationService = NotificationService();
  late String _currentStatus;
  late TextEditingController _notesController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _currentStatus = widget.application.status;
    _notesController = TextEditingController(text: widget.application.notes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Color get _statusColor {
    switch (_currentStatus) {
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

  Future<void> _refreshInBackground() async {
    try {
      await Future.wait([
        _repository.fetchApplications(),
        _repository.fetchScholarships(),
        _repository.fetchAnnouncements(),
      ]);
    } catch (_) {
      // Best effort background refresh; failures are surfaced by the caller flows.
    }
  }

  void _handleBackPressed() {
    unawaited(_refreshInBackground());
    Navigator.pop(context, true);
  }

  Future<void> _saveChanges() async {
    setState(() => _saving = true);
    try {
      await _repository.updateApplication(
        id: widget.application.id,
        status: _currentStatus,
        notes: _notesController.text.trim(),
      );

      Object? emailError;
      try {
        await _notificationService.sendApplicationUpdateEmail(
          applicationId: widget.application.id,
          studentEmail: widget.application.studentEmail,
          studentName: widget.application.studentName,
          scholarshipName: widget.application.scholarshipName,
          status: _currentStatus,
          notes: _notesController.text.trim(),
        );
      } catch (error) {
        emailError = error;
      }

      if (!mounted) return;
      if (emailError == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Application updated successfully.')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Application updated in the database, but email notification failed: $emailError',
            ),
          ),
        );
      }

      unawaited(_refreshInBackground());
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Update failed: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _deleteApplication() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete application'),
        content: const Text('This will permanently delete the application.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _saving = true);
    try {
      await _repository.deleteApplication(widget.application.id);
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application deleted.')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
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
                  onPressed: _handleBackPressed,
                  icon: const Icon(Icons.arrow_back_ios, size: 18, color: kNavy),
                  style: IconButton.styleFrom(
                    backgroundColor: kWhite,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
                const SizedBox(width: 12),
                const Text('Application Details',
                    style: TextStyle(fontSize: 24, color: kNavy, fontWeight: FontWeight.w700)),
                const Spacer(),
                TextButton.icon(
                  onPressed: _saving ? null : _deleteApplication,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete'),
                ),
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
                      _Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 30,
                                  backgroundColor: kNavy,
                                  child: Text(app.studentName.isNotEmpty ? app.studentName[0] : '?',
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
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Scholarship Details',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kNavy)),
                            const SizedBox(height: 16),
                            _InfoRow('Scholarship', app.scholarshipName),
                            _InfoRow('Type', app.scholarshipType),
                            _InfoRow('Amount', app.amount),
                            _InfoRow('Date Submitted', app.submittedDateLabel),
                            _InfoRow('Application ID', app.id),
                            if (app.documentUrl != null && app.documentUrl!.isNotEmpty)
                              _InfoRow('Document URL', app.documentUrl!),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Admin Notes',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kNavy)),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _notesController,
                              maxLines: 6,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                hintText: 'Enter internal notes or feedback for the applicant',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  flex: 2,
                  child: Column(
                    children: [
                      _Card(
                        child: Column(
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
                            ...['Pending', 'Under Review', 'Approved', 'Rejected'].map(
                              (status) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: _saving ? null : () => setState(() => _currentStatus = status),
                                    style: OutlinedButton.styleFrom(
                                      backgroundColor: _currentStatus == status ? kNavy : kWhite,
                                      foregroundColor: _currentStatus == status ? kWhite : kNavy,
                                      side: BorderSide(color: _currentStatus == status ? kNavy : kBorder),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                    ),
                                    child: Text(status, style: const TextStyle(fontSize: 13)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _saving ? null : _saveChanges,
                                child: _saving
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2, color: kWhite),
                                      )
                                    : const Text('Save Changes'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Requirements',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kNavy)),
                            const SizedBox(height: 12),
                            if (app.requirements.isEmpty)
                              const Text('No requirement data available.', style: TextStyle(color: kMuted))
                            else
                              ...app.requirements.map((requirement) => Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 16),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(requirement,
                                              style: const TextStyle(fontSize: 13, color: kText)),
                                        ),
                                      ],
                                    ),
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
          SizedBox(
              width: 120,
              child: Text(label, style: const TextStyle(fontSize: 13, color: kMuted, fontWeight: FontWeight.w500))),
          Expanded(
              child: Text(value, style: const TextStyle(fontSize: 13, color: kText, fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}