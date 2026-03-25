import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/action_item.dart';

class ActionItemsStore {
  static const _key = 'action_items_v1';

  Future<List<ActionItem>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    return _sort(ActionItem.decodeList(raw));
  }

  Future<void> seedIfEmpty() async {
    final prefs = await SharedPreferences.getInstance();
    if ((prefs.getString(_key) ?? '').isNotEmpty) {
      return;
    }

    final now = DateTime.now();
    final seeded = [
      ActionItem(
        id: _generateId(),
        kind: 'alert',
        bucket: 'Inbox',
        title: 'Internship alert',
        subtitle: 'Philips internship email matched your criteria.',
        updatedAtIso: now.toIso8601String(),
      ),
      ActionItem(
        id: _generateId(),
        kind: 'approval',
        bucket: 'Inbox',
        title: 'Approval needed',
        subtitle: 'Create reminder for deadline on Friday 5 PM.',
        updatedAtIso: now.subtract(const Duration(minutes: 1)).toIso8601String(),
      ),
      ActionItem(
        id: _generateId(),
        kind: 'reminder',
        bucket: 'Today',
        title: 'Submit resume',
        subtitle: 'Reminder at 7:00 PM',
        updatedAtIso: now.subtract(const Duration(minutes: 2)).toIso8601String(),
        scheduledAtIso: now.add(const Duration(hours: 2)).toIso8601String(),
      ),
      ActionItem(
        id: _generateId(),
        kind: 'task',
        bucket: 'Today',
        title: 'Review smart notes',
        subtitle: '15 minute focus block',
        updatedAtIso: now.subtract(const Duration(minutes: 3)).toIso8601String(),
      ),
      ActionItem(
        id: _generateId(),
        kind: 'task',
        bucket: 'Done',
        title: 'Call clinic',
        subtitle: 'Completed this morning',
        updatedAtIso: now.subtract(const Duration(minutes: 4)).toIso8601String(),
      ),
    ];

    await prefs.setString(_key, ActionItem.encodeList(seeded));
  }

  Future<List<ActionItem>> createReminder({
    required String title,
    required DateTime scheduledAt,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final current = ActionItem.decodeList(prefs.getString(_key));
    final item = ActionItem(
      id: _generateId(),
      kind: 'reminder',
      bucket: 'Today',
      title: title,
      subtitle: 'Reminder at ${_formatTime(scheduledAt)}',
      updatedAtIso: DateTime.now().toIso8601String(),
      scheduledAtIso: scheduledAt.toIso8601String(),
    );
    current.add(item);
    final sorted = _sort(current);
    await prefs.setString(_key, ActionItem.encodeList(sorted));
    return sorted;
  }

  Future<List<ActionItem>> updateBucket({
    required String id,
    required String bucket,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final current = ActionItem.decodeList(prefs.getString(_key));
    final updated = current
        .map((item) => item.id == id
            ? item.copyWith(
                bucket: bucket,
                updatedAtIso: DateTime.now().toIso8601String(),
              )
            : item)
        .toList();
    final sorted = _sort(updated);
    await prefs.setString(_key, ActionItem.encodeList(sorted));
    return sorted;
  }

  List<ActionItem> _sort(List<ActionItem> items) {
    final copy = [...items];
    copy.sort((a, b) => b.updatedAtIso.compareTo(a.updatedAtIso));
    return copy;
  }

  String _generateId() {
    final random = Random.secure();
    return '${DateTime.now().microsecondsSinceEpoch}-${random.nextInt(999999)}';
  }

  String _formatTime(DateTime value) {
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final suffix = value.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $suffix';
  }
}
