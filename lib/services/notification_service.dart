import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_service.dart';

class NotificationService {
  final SupabaseClient _client = SupabaseService.client;

  Future<void> sendApplicationUpdateEmail({
    required String applicationId,
    required String studentEmail,
    required String studentName,
    required String scholarshipName,
    required String status,
    required String notes,
  }) async {
    try {
      await _client.functions.invoke(
        'send-application-status-email',
        body: {
          'application_id': applicationId,
          'student_email': studentEmail,
          'student_name': studentName,
          'scholarship_name': scholarshipName,
          'status': status,
          'notes': notes,
        },
      );
    } catch (_) {
      rethrow;
    }
  }
}
