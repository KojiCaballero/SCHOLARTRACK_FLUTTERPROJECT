class AnnouncementItem {
  final String id;
  final String title;
  final String body;
  final String createdBy;
  final DateTime? createdAt;

  const AnnouncementItem({
    required this.id,
    required this.title,
    required this.body,
    required this.createdBy,
    required this.createdAt,
  });

  factory AnnouncementItem.fromMap(Map<String, dynamic> map) {
    return AnnouncementItem(
      id: '${map['id']}',
      title: '${map['title'] ?? ''}',
      body: '${map['body'] ?? ''}',
      createdBy: '${map['created_by'] ?? ''}',
      createdAt: DateTime.tryParse('${map['created_at'] ?? ''}'),
    );
  }
}
