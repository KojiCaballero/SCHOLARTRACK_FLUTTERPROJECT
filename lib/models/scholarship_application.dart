class ScholarshipApplication {
  final String id;
  final String studentName;
  final String studentEmail;
  final String studentId;
  final String course;
  final String yearLevel;
  final String scholarshipId;
  final String scholarshipName;
  final String scholarshipType;
  final String status;
  final DateTime? submittedAt;
  final String amount;
  final List<String> requirements;
  final String notes;
  final String? documentUrl;
  final DateTime? updatedAt;

  const ScholarshipApplication({
    required this.id,
    required this.studentName,
    required this.studentEmail,
    required this.studentId,
    required this.course,
    required this.yearLevel,
    required this.scholarshipId,
    required this.scholarshipName,
    required this.scholarshipType,
    required this.status,
    required this.submittedAt,
    required this.amount,
    required this.requirements,
    required this.notes,
    required this.documentUrl,
    required this.updatedAt,
  });

  factory ScholarshipApplication.fromMap(Map<String, dynamic> map) {
    final scholarship = map['scholarships'] as Map<String, dynamic>? ?? {};
    return ScholarshipApplication(
      id: '${map['id']}',
      studentName: '${map['student_name'] ?? ''}',
      studentEmail: '${map['student_email'] ?? ''}',
      studentId: '${map['student_id'] ?? ''}',
      course: '${map['course'] ?? ''}',
      yearLevel: '${map['year_level'] ?? ''}',
      scholarshipId: '${map['scholarship_id'] ?? ''}',
      scholarshipName: '${scholarship['title'] ?? map['scholarship_name'] ?? ''}',
      scholarshipType: '${map['scholarship_type'] ?? scholarship['type'] ?? ''}',
      status: _statusToDisplayLabel(map['status']),
      submittedAt: _parseDate(map['submitted_at'] ?? map['notes_submitted_at']),
      amount: '${map['amount'] ?? scholarship['amount'] ?? ''}',
      requirements: _parseRequirements(map['requirements'] ?? scholarship['requirements']),
      notes: '${map['notes'] ?? ''}',
      documentUrl: map['document_url']?.toString(),
      updatedAt: _parseDate(map['updated_at']),
    );
  }

  static String _statusToDisplayLabel(dynamic value) {
    final normalized = value
            ?.toString()
            .trim()
            .toLowerCase()
            .replaceAll(' ', '_') ??
        '';

    switch (normalized) {
      case 'submitted':
      case 'pending':
        return 'Pending';
      case 'under_review':
        return 'Under Review';
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      default:
        if (normalized.isEmpty) return '';
        return normalized
            .split('_')
            .map((part) => part.isEmpty ? part : '${part[0].toUpperCase()}${part.substring(1)}')
            .join(' ');
    }
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    return DateTime.tryParse(value.toString());
  }

  static List<String> _parseRequirements(dynamic value) {
    if (value == null) return const [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    final text = value.toString().trim();
    if (text.isEmpty) return const [];
    if (text.startsWith('[') && text.endsWith(']')) {
      final inner = text.substring(1, text.length - 1);
      return inner
          .split(',')
          .map((e) => e.replaceAll('"', '').replaceAll("'", '').trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return text.split('||').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }

  String get submittedDateLabel {
    final value = submittedAt;
    if (value == null) return '—';
    return '${value.month}/${value.day}/${value.year}';
  }
}
