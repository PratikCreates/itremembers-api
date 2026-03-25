import 'dart:convert';

class PrivateNote {
  const PrivateNote({
    required this.id,
    required this.title,
    required this.body,
    required this.isPinned,
    required this.updatedAtIso,
  });

  final String id;
  final String title;
  final String body;
  final bool isPinned;
  final String updatedAtIso;

  PrivateNote copyWith({
    String? id,
    String? title,
    String? body,
    bool? isPinned,
    String? updatedAtIso,
  }) {
    return PrivateNote(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      isPinned: isPinned ?? this.isPinned,
      updatedAtIso: updatedAtIso ?? this.updatedAtIso,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'isPinned': isPinned,
      'updatedAtIso': updatedAtIso,
    };
  }

  factory PrivateNote.fromMap(Map<String, dynamic> map) {
    return PrivateNote(
      id: map['id'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      isPinned: map['isPinned'] as bool? ?? false,
      updatedAtIso: map['updatedAtIso'] as String,
    );
  }

  static List<PrivateNote> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    final values = jsonDecode(raw) as List<dynamic>;
    return values
        .map((item) => PrivateNote.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  static String encodeList(List<PrivateNote> notes) {
    return jsonEncode(notes.map((note) => note.toMap()).toList());
  }
}
