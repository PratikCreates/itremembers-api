import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/private_note.dart';

class PrivateNotesStore {
  static const _key = 'private_notes_v1';

  Future<List<PrivateNote>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    final notes = PrivateNote.decodeList(raw);
    return _sort(notes);
  }

  Future<List<PrivateNote>> saveNote({
    required String title,
    required String body,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final current = PrivateNote.decodeList(prefs.getString(_key));
    final note = PrivateNote(
      id: _generateId(),
      title: title,
      body: body,
      isPinned: false,
      updatedAtIso: DateTime.now().toIso8601String(),
    );
    current.add(note);
    final sorted = _sort(current);
    await prefs.setString(_key, PrivateNote.encodeList(sorted));
    return sorted;
  }

  Future<List<PrivateNote>> togglePin(String noteId) async {
    final prefs = await SharedPreferences.getInstance();
    final current = PrivateNote.decodeList(prefs.getString(_key));
    final updated = current
        .map((note) => note.id == noteId
            ? note.copyWith(
                isPinned: !note.isPinned,
                updatedAtIso: DateTime.now().toIso8601String(),
              )
            : note)
        .toList();
    final sorted = _sort(updated);
    await prefs.setString(_key, PrivateNote.encodeList(sorted));
    return sorted;
  }

  Future<void> seedIfEmpty() async {
    final prefs = await SharedPreferences.getInstance();
    if ((prefs.getString(_key) ?? '').isNotEmpty) {
      return;
    }
    final seeded = [
      PrivateNote(
        id: _generateId(),
        title: 'Private Note',
        body: 'Buy toothpaste, print ID card, call clinic.',
        isPinned: false,
        updatedAtIso: DateTime.now().toIso8601String(),
      ),
    ];
    await prefs.setString(_key, PrivateNote.encodeList(seeded));
  }

  List<PrivateNote> _sort(List<PrivateNote> notes) {
    final copy = [...notes];
    copy.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.updatedAtIso.compareTo(a.updatedAtIso);
    });
    return copy;
  }

  String _generateId() {
    final random = Random.secure();
    return '${DateTime.now().microsecondsSinceEpoch}-${random.nextInt(999999)}';
  }
}
