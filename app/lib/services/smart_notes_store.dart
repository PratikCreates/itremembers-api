import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/smart_note.dart';

class SmartNotesStore {
  static const _key = 'smart_notes_v1';

  Future<List<SmartNote>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    final notes = SmartNote.decodeList(raw);
    notes.sort((a, b) => b.updatedAtIso.compareTo(a.updatedAtIso));
    return notes;
  }

  Future<void> seedIfEmpty() async {
    final prefs = await SharedPreferences.getInstance();
    if ((prefs.getString(_key) ?? '').isNotEmpty) {
      return;
    }
    final now = DateTime.now();
    final seeded = [
      SmartNote(
        id: _generateId(),
        type: 'journal',
        title: 'Smart Journal',
        subtitle: 'Weekly reflection',
        body: 'You have missed two internship deadlines after 8 PM. Schedule deadline reviews earlier.',
        prompt: 'Daily prompt: What is your main focus for today?',
        updatedAtIso: now.toIso8601String(),
      ),
      SmartNote(
        id: _generateId(),
        type: 'note',
        title: 'Context hint',
        subtitle: 'Recovered from notes',
        body: 'You were collecting job forms and need to finish the Google OAuth callback next.',
        updatedAtIso: now.subtract(const Duration(minutes: 1)).toIso8601String(),
      ),
    ];
    await prefs.setString(_key, SmartNote.encodeList(seeded));
  }

  Future<List<SmartNote>> saveNote({
    required String type,
    required String title,
    required String subtitle,
    required String body,
    String? prompt,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final current = SmartNote.decodeList(prefs.getString(_key));
    current.add(
      SmartNote(
        id: _generateId(),
        type: type,
        title: title,
        subtitle: subtitle,
        body: body,
        prompt: prompt,
        updatedAtIso: DateTime.now().toIso8601String(),
      ),
    );
    current.sort((a, b) => b.updatedAtIso.compareTo(a.updatedAtIso));
    await prefs.setString(_key, SmartNote.encodeList(current));
    return current;
  }

  String _generateId() {
    final random = Random.secure();
    return '${DateTime.now().microsecondsSinceEpoch}-${random.nextInt(999999)}';
  }
}
