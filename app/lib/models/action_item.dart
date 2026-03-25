import 'dart:convert';

class ActionItem {
  const ActionItem({
    required this.id,
    required this.kind,
    required this.bucket,
    required this.title,
    required this.subtitle,
    required this.updatedAtIso,
    this.scheduledAtIso,
  });

  final String id;
  final String kind;
  final String bucket;
  final String title;
  final String subtitle;
  final String updatedAtIso;
  final String? scheduledAtIso;

  ActionItem copyWith({
    String? id,
    String? kind,
    String? bucket,
    String? title,
    String? subtitle,
    String? updatedAtIso,
    String? scheduledAtIso,
  }) {
    return ActionItem(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      bucket: bucket ?? this.bucket,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      updatedAtIso: updatedAtIso ?? this.updatedAtIso,
      scheduledAtIso: scheduledAtIso ?? this.scheduledAtIso,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kind': kind,
      'bucket': bucket,
      'title': title,
      'subtitle': subtitle,
      'updatedAtIso': updatedAtIso,
      'scheduledAtIso': scheduledAtIso,
    };
  }

  factory ActionItem.fromMap(Map<String, dynamic> map) {
    return ActionItem(
      id: map['id'] as String,
      kind: map['kind'] as String,
      bucket: map['bucket'] as String,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String,
      updatedAtIso: map['updatedAtIso'] as String,
      scheduledAtIso: map['scheduledAtIso'] as String?,
    );
  }

  static List<ActionItem> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    final values = jsonDecode(raw) as List<dynamic>;
    return values
        .map((item) => ActionItem.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  static String encodeList(List<ActionItem> items) {
    return jsonEncode(items.map((item) => item.toMap()).toList());
  }
}
