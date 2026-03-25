import 'dart:convert';

class SmartNote {
  const SmartNote({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.updatedAtIso,
    this.prompt,
  });

  final String id;
  final String type;
  final String title;
  final String subtitle;
  final String body;
  final String updatedAtIso;
  final String? prompt;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'subtitle': subtitle,
      'body': body,
      'updatedAtIso': updatedAtIso,
      'prompt': prompt,
    };
  }

  factory SmartNote.fromMap(Map<String, dynamic> map) {
    return SmartNote(
      id: map['id'] as String,
      type: map['type'] as String,
      title: map['title'] as String,
      subtitle: map['subtitle'] as String,
      body: map['body'] as String,
      updatedAtIso: map['updatedAtIso'] as String,
      prompt: map['prompt'] as String?,
    );
  }

  static List<SmartNote> decodeList(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    final values = jsonDecode(raw) as List<dynamic>;
    return values
        .map((item) => SmartNote.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  static String encodeList(List<SmartNote> notes) {
    return jsonEncode(notes.map((note) => note.toMap()).toList());
  }
}
