class ScholarshipItem {
  final String id;
  final String title;
  final String description;
  final String deadline;
  final String imageUrl;
  final List<String> requirements;
  final bool isOpen;
  final DateTime? createdAt;
  final int applicantCount;

  const ScholarshipItem({
    required this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.imageUrl,
    required this.requirements,
    required this.isOpen,
    required this.createdAt,
    required this.applicantCount,
  });

  factory ScholarshipItem.fromMap(Map<String, dynamic> map) {
    return ScholarshipItem(
      id: '${map['id']}',
      title: '${map['title'] ?? ''}',
      description: '${map['description'] ?? ''}',
      deadline: '${map['deadline'] ?? ''}',
      imageUrl: '${map['image_url'] ?? ''}',
      requirements: _parseRequirements(map['requirements']),
      isOpen: map['is_open'] == true,
      createdAt: DateTime.tryParse('${map['created_at'] ?? ''}'),
      applicantCount: (map['applications'] as List?)?.length ?? 0,
    );
  }

  static List<String> _parseRequirements(dynamic value) {
    if (value == null) return const [];
    if (value is List) return value.map((e) => e.toString()).toList();
    return value.toString().split('||').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
  }
}
