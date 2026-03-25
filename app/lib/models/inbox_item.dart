class InboxItem {
  const InboxItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.summary,
    required this.sourceType,
    required this.metadata,
  });

  final String id;
  final String kind;
  final String title;
  final String summary;
  final String sourceType;
  final Map<String, dynamic> metadata;

  factory InboxItem.fromJson(Map<String, dynamic> json) {
    return InboxItem(
      id: json['id'] as String,
      kind: json['kind'] as String,
      title: json['title'] as String,
      summary: json['summary'] as String,
      sourceType: json['source_type'] as String? ?? 'system',
      metadata: Map<String, dynamic>.from(json['metadata'] as Map? ?? const {}),
    );
  }
}
