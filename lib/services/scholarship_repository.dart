import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/announcement_item.dart';
import '../models/scholarship_application.dart';
import '../models/scholarship_item.dart';
import 'supabase_service.dart';

class ScholarshipRepository {
  final SupabaseClient _client = SupabaseService.client;

  String _toDbStatus(String status) {
    final normalized = status.trim().toLowerCase().replaceAll(' ', '_');
    if (normalized == 'pending') return 'submitted';
    return normalized;
  }

  Future<List<ScholarshipApplication>> fetchApplications({String? status}) async {
    var query = _client.from('applications').select('''
          id,
          scholarship_id,
          user_id,
          status,
          document_url,
          notes_submitted_at,
          updated_at,
          submitted_at,
          notes,
          amount,
          scholarship_type,
          student_name,
          student_email,
          student_id,
          course,
          year_level,
          scholarships:scholarships (
            id,
            title,
            description,
            deadline,
            image_url,
            requirements,
            is_open
          )
        ''');

    if (status != null && status.isNotEmpty && status != 'All') {
      query = query.eq('status', status);
    }

    final response = await query.order('updated_at', ascending: false);
    return (response as List<dynamic>)
        .map((item) => ScholarshipApplication.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<ScholarshipApplication?> fetchApplicationById(String id) async {
    final response = await _client.from('applications').select('''
          id,
          scholarship_id,
          user_id,
          status,
          document_url,
          notes_submitted_at,
          updated_at,
          submitted_at,
          notes,
          amount,
          scholarship_type,
          student_name,
          student_email,
          student_id,
          course,
          year_level,
          scholarships:scholarships (
            id,
            title,
            description,
            deadline,
            image_url,
            requirements,
            is_open
          )
        ''').eq('id', id).maybeSingle();

    if (response == null) return null;
    return ScholarshipApplication.fromMap(response);
  }

  Future<void> updateApplication({
    required String id,
    required String status,
    String? notes,
  }) async {
    await _client.from('applications').update({
      'status': _toDbStatus(status),
      if (notes != null) 'notes': notes,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  Future<void> createApplication(Map<String, dynamic> data) async {
    if (data['status'] is String) {
      data['status'] = _toDbStatus(data['status'] as String);
    }
    await _client.from('applications').insert(data);
  }

  Future<void> deleteApplication(String id) async {
    await _client.from('applications').delete().eq('id', id);
  }

  Future<List<ScholarshipItem>> fetchScholarships() async {
    final response = await _client.from('scholarships').select('''
          id,
          created_at,
          title,
          description,
          deadline,
          image_url,
          requirements,
          is_open,
          applications (
            id
          )
        ''').order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((item) => ScholarshipItem.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<ScholarshipApplication>> fetchApplicantsForScholarship(String scholarshipId) {
    return fetchApplicationsForScholarship(scholarshipId);
  }

  Future<List<ScholarshipApplication>> fetchApplicationsForScholarship(String scholarshipId) async {
    final response = await _client.from('applications').select('''
          id,
          scholarship_id,
          user_id,
          status,
          document_url,
          notes_submitted_at,
          updated_at,
          submitted_at,
          notes,
          amount,
          scholarship_type,
          student_name,
          student_email,
          student_id,
          course,
          year_level,
          scholarships:scholarships (
            id,
            title,
            description,
            deadline,
            image_url,
            requirements,
            is_open
          )
        ''').eq('scholarship_id', scholarshipId).order('updated_at', ascending: false);

    return (response as List<dynamic>)
        .map((item) => ScholarshipApplication.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<AnnouncementItem>> fetchAnnouncements() async {
    final response = await _client.from('announcements').select('''
          id,
          title,
          body,
          created_by,
          created_at
        ''').order('created_at', ascending: false);

    return (response as List<dynamic>)
        .map((item) => AnnouncementItem.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> createAnnouncement({
    required String title,
    required String body,
  }) async {
    final currentUserId = _client.auth.currentUser?.id;
    if (currentUserId == null || currentUserId.isEmpty) {
      throw StateError('You must be logged in to post an announcement.');
    }

    await _client.from('announcements').insert({
      'title': title,
      'body': body,
      'created_by': currentUserId,
    });
  }

  Future<void> updateAnnouncement({
    required String id,
    required String title,
    required String body,
  }) async {
    await _client.from('announcements').update({
      'title': title,
      'body': body,
    }).eq('id', id);
  }

  Future<void> deleteAnnouncement(String id) async {
    await _client.from('announcements').delete().eq('id', id);
  }
}
