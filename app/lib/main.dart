import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'firebase_options.dart';
import 'models/action_item.dart';
import 'models/inbox_item.dart';
import 'models/private_note.dart';
import 'models/smart_note.dart';
import 'services/action_items_store.dart';
import 'services/notification_service.dart';
import 'services/private_notes_store.dart';
import 'services/smart_notes_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await NotificationService.instance.initialize();
  runApp(const ItRemembersApp());
}

class ItRemembersApp extends StatefulWidget {
  const ItRemembersApp({super.key});

  @override
  State<ItRemembersApp> createState() => _ItRemembersAppState();
}

class _ItRemembersAppState extends State<ItRemembersApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ItRemembers',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      home: HomeShell(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: () {
          setState(() {
            _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
          });
        },
      ),
    );
  }
}

ThemeData _buildLightTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF0F766E),
    brightness: Brightness.light,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: const Color(0xFFF3EFE5),
    cardColor: const Color(0xFFF8FBFA),
    textTheme: ThemeData.light().textTheme.apply(
          bodyColor: const Color(0xFF172026),
          displayColor: const Color(0xFF172026),
        ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFFE7EFEA),
      indicatorColor: const Color(0xFFCBE8DF),
      labelTextStyle: WidgetStatePropertyAll(
        const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        textStyle: WidgetStatePropertyAll(
          const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        side: WidgetStatePropertyAll(
          const BorderSide(color: Color(0xFF44535F)),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFFC3E6DE);
          }
          return const Color(0xFFF3EFE5);
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF14322E);
          }
          return const Color(0xFF1F2933);
        }),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: const Color(0xFFE6F2ED),
      selectedColor: const Color(0xFFC8EEE0),
      side: BorderSide.none,
      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );
}

ThemeData _buildDarkTheme() {
  const accent = Color(0xFF6AF7A3);
  const darkBg = Color(0xFF0B0C0F);
  const panel = Color(0xFF181A20);
  const panelSoft = Color(0xFF21242B);

  final scheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: Brightness.dark,
  ).copyWith(
    primary: accent,
    surface: panel,
    onSurface: Colors.white,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: darkBg,
    cardColor: panel,
    textTheme: ThemeData.dark().textTheme.apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: const Color(0xFF111318),
      indicatorColor: accent.withValues(alpha: 0.18),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final color = states.contains(WidgetState.selected) ? accent : const Color(0xFF8B919B);
        return IconThemeData(color: color);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final color = states.contains(WidgetState.selected) ? accent : const Color(0xFF8B919B);
        return TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color);
      }),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        padding: const WidgetStatePropertyAll(
          EdgeInsets.symmetric(vertical: 14),
        ),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        side: const WidgetStatePropertyAll(
          BorderSide(color: Color(0xFF373B44)),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return accent;
          }
          return panelSoft;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const Color(0xFF0D0F12);
          }
          return const Color(0xFF9DA3AE);
        }),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: panelSoft,
      selectedColor: accent.withValues(alpha: 0.2),
      side: BorderSide.none,
      labelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: panelSoft,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF363A43)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF363A43)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
    ),
  );
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const NotesView(),
      const TasksView(),
    ];
    final palette = AppPalette.of(context);

    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Row(
          children: [
            Icon(Icons.bookmark_added_rounded, color: palette.accent),
            const SizedBox(width: 10),
            const Text('ItRemembers'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: widget.isDarkMode ? 'Use light mode' : 'Use dark mode',
            onPressed: widget.onToggleTheme,
            icon: Icon(widget.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
          ),
          const _EnvironmentChip(name: 'Personal'),
          const SizedBox(width: 12),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              palette.background,
              palette.backgroundSoft,
            ],
          ),
        ),
        child: SafeArea(
          top: false,
          child: pages[_currentIndex],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: palette.accent,
        foregroundColor: palette.onAccent,
        onPressed: () => _openChatSheet(context),
        icon: const Icon(Icons.auto_awesome),
        label: const Text('Ask'),
      ),
      bottomNavigationBar: NavigationBar(
        height: 78,
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.notes_outlined),
            selectedIcon: Icon(Icons.notes),
            label: 'Notes',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Tasks',
          ),
        ],
      ),
    );
  }

  void _openChatSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: AppPalette.of(context).panel,
      builder: (context) => const AskSheet(),
    );
  }
}

class NotesView extends StatefulWidget {
  const NotesView({super.key});

  @override
  State<NotesView> createState() => _NotesViewState();
}

class _NotesViewState extends State<NotesView> {
  int _segment = 1;
  final PrivateNotesStore _privateStore = PrivateNotesStore();
  final SmartNotesStore _smartStore = SmartNotesStore();
  late Future<List<PrivateNote>> _privateNotesFuture;
  late Future<List<SmartNote>> _smartNotesFuture;

  @override
  void initState() {
    super.initState();
    _privateNotesFuture = _loadPrivateNotes();
    _smartNotesFuture = _loadSmartNotes();
  }

  Future<List<PrivateNote>> _loadPrivateNotes() async {
    await _privateStore.seedIfEmpty();
    return _privateStore.load();
  }

  Future<List<SmartNote>> _loadSmartNotes() async {
    await _smartStore.seedIfEmpty();
    return _smartStore.load();
  }

  Uri get _memoryItemsUri => Uri.parse(
        const String.fromEnvironment(
          'ITREMEMBERS_MEMORY_ITEMS_URL',
          defaultValue: 'http://10.0.2.2:8000/memory/items',
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
      children: [
        const BackendHealthCard(),
        const SizedBox(height: 18),
        const _ConnectGoogleCard(),
        const SizedBox(height: 18),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Private')),
            ButtonSegment(value: 1, label: Text('Smart')),
          ],
          selected: {_segment},
          onSelectionChanged: (selection) => setState(() => _segment = selection.first),
        ),
        const SizedBox(height: 18),
        if (_segment == 0) ...[
          _PrivateNotesToolbar(
            onAddNote: _showAddPrivateNote,
            onRequestPermission: _requestNotificationPermission,
            onScheduleTestReminder: _scheduleTestReminder,
          ),
          const SizedBox(height: 14),
          FutureBuilder<List<PrivateNote>>(
            future: _privateNotesFuture,
            builder: (context, snapshot) {
              final notes = snapshot.data ?? const <PrivateNote>[];
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return Column(
                children: [
                  for (final note in notes)
                    _PrivateNoteCard(
                      note: note,
                      onTogglePin: () async {
                        final updated = await _privateStore.togglePin(note.id);
                        setState(() {
                          _privateNotesFuture = Future.value(updated);
                        });
                      },
                    ),
                ],
              );
            },
          ),
        ],
        if (_segment == 1) ...[
          _SmartNotesToolbar(
            onAddSmartNote: _showAddSmartNote,
            onAddJournalEntry: _showAddJournalEntry,
          ),
          const SizedBox(height: 14),
          FutureBuilder<List<SmartNote>>(
            future: _smartNotesFuture,
            builder: (context, snapshot) {
              final notes = snapshot.data ?? const <SmartNote>[];
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return Column(
                children: [
                  for (final note in notes)
                    _MemoryCard(
                      title: note.title,
                      subtitle: note.subtitle,
                      body: note.body,
                      prompt: note.prompt,
                    ),
                ],
              );
            },
          ),
        ],
      ],
    );
  }

  Future<void> _showAddPrivateNote() async {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppPalette.of(context).panel,
      builder: (sheetContext) {
        final palette = AppPalette.of(sheetContext);
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New private note',
                style: Theme.of(sheetContext).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleController,
                style: TextStyle(color: palette.primaryText),
                decoration: const InputDecoration(hintText: 'Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyController,
                maxLines: 4,
                style: TextStyle(color: palette.primaryText),
                decoration: const InputDecoration(hintText: 'Write your note'),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () async {
                  final title = titleController.text.trim();
                  final body = bodyController.text.trim();
                  if (title.isEmpty || body.isEmpty) {
                    return;
                  }
                  final updated = await _privateStore.saveNote(title: title, body: body);
                  if (!mounted) {
                    return;
                  }
                  setState(() {
                    _privateNotesFuture = Future.value(updated);
                  });
                  if (sheetContext.mounted) {
                    final navigator = Navigator.of(sheetContext);
                    if (navigator.canPop()) {
                      navigator.pop();
                    }
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showAddSmartNote() async {
    await _showAddSmartEntrySheet(
      type: 'note',
      titleLabel: 'New smart note',
      subtitleHint: 'Recovered from notes',
    );
  }

  Future<void> _showAddJournalEntry() async {
    await _showAddSmartEntrySheet(
      type: 'journal',
      titleLabel: 'New journal entry',
      subtitleHint: 'Weekly reflection',
      promptHint: 'Daily prompt',
    );
  }

  Future<void> _showAddSmartEntrySheet({
    required String type,
    required String titleLabel,
    required String subtitleHint,
    String? promptHint,
  }) async {
    final titleController = TextEditingController();
    final subtitleController = TextEditingController(text: subtitleHint);
    final bodyController = TextEditingController();
    final promptController = TextEditingController(text: promptHint ?? '');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppPalette.of(context).panel,
      builder: (sheetContext) {
        final palette = AppPalette.of(sheetContext);
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titleLabel,
                style: Theme.of(sheetContext).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleController,
                style: TextStyle(color: palette.primaryText),
                decoration: const InputDecoration(hintText: 'Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subtitleController,
                style: TextStyle(color: palette.primaryText),
                decoration: const InputDecoration(hintText: 'Subtitle'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyController,
                maxLines: 4,
                style: TextStyle(color: palette.primaryText),
                decoration: const InputDecoration(hintText: 'Body'),
              ),
              if (type == 'journal') ...[
                const SizedBox(height: 12),
                TextField(
                  controller: promptController,
                  style: TextStyle(color: palette.primaryText),
                  decoration: const InputDecoration(hintText: 'Prompt'),
                ),
              ],
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () async {
                  final title = titleController.text.trim();
                  final subtitle = subtitleController.text.trim();
                  final body = bodyController.text.trim();
                  if (title.isEmpty || subtitle.isEmpty || body.isEmpty) {
                    return;
                  }
                  final updated = await _smartStore.saveNote(
                    type: type,
                    title: title,
                    subtitle: subtitle,
                    body: body,
                    prompt: type == 'journal' ? promptController.text.trim() : null,
                  );
                  await _syncSmartEntryToMemory(
                    type: type,
                    title: title,
                    subtitle: subtitle,
                    body: body,
                    prompt: type == 'journal' ? promptController.text.trim() : null,
                  );
                  if (!mounted) {
                    return;
                  }
                  setState(() {
                    _smartNotesFuture = Future.value(updated);
                    _segment = 1;
                  });
                  if (sheetContext.mounted) {
                    final navigator = Navigator.of(sheetContext);
                    if (navigator.canPop()) {
                      navigator.pop();
                    }
                  }
                },
                child: Text(type == 'journal' ? 'Save journal' : 'Save smart note'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _requestNotificationPermission() async {
    final granted = await NotificationService.instance.requestNotificationPermission();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          granted
              ? 'Notification and exact-alarm permissions requested.'
              : 'Permission not fully granted. Reminders may be limited.',
        ),
      ),
    );
  }

  Future<void> _scheduleTestReminder() async {
    final when = DateTime.now().add(const Duration(minutes: 1));
    await NotificationService.instance.scheduleReminder(
      id: 1001,
      title: 'ItRemembers reminder',
      body: 'This is your test reminder from the private notes flow.',
      scheduledAt: when,
    );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reminder scheduled for ${when.hour}:${when.minute.toString().padLeft(2, '0')}.',
        ),
      ),
    );
  }

  Future<void> _syncSmartEntryToMemory({
    required String type,
    required String title,
    required String subtitle,
    required String body,
    String? prompt,
  }) async {
    try {
      await http.post(
        _memoryItemsUri,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': 'demo-user',
          'environment_id': 'personal-env',
          'source_type': type == 'journal' ? 'journal' : 'smart_note',
          'title': title,
          'subtitle': subtitle,
          'body': body,
          'prompt': prompt,
          'metadata': {
            'local_mode': 'smart',
          },
        }),
      ).timeout(const Duration(seconds: 5));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saved locally, but backend memory sync is unavailable right now.'),
        ),
      );
    }
  }
}

class TasksView extends StatefulWidget {
  const TasksView({super.key});

  @override
  State<TasksView> createState() => _TasksViewState();
}

class _TasksViewState extends State<TasksView> {
  int _segment = 0;
  final ActionItemsStore _store = ActionItemsStore();
  late Future<List<InboxItem>> _inboxItemsFuture;
  late Future<List<ActionItem>> _itemsFuture;

  Uri get _inboxItemsUri => Uri.parse(
        const String.fromEnvironment(
          'ITREMEMBERS_INBOX_URL',
          defaultValue: 'http://10.0.2.2:8000/inbox/items?user_id=demo-user&environment_id=personal-env',
        ),
      );

  Uri get _inboxSeedUri => Uri.parse(
        const String.fromEnvironment(
          'ITREMEMBERS_INBOX_SEED_URL',
          defaultValue: 'http://10.0.2.2:8000/inbox/demo-seed?user_id=demo-user&environment_id=personal-env',
        ),
      );

  @override
  void initState() {
    super.initState();
    _inboxItemsFuture = _loadInboxItems();
    _itemsFuture = _loadItems();
  }

  Future<List<InboxItem>> _loadInboxItems() async {
    final response = await http.get(_inboxItemsUri).timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) {
      return const <InboxItem>[];
    }
    final payload = jsonDecode(response.body) as Map<String, dynamic>;
    return (payload['items'] as List<dynamic>? ?? const [])
        .map((item) => InboxItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<ActionItem>> _loadItems() async {
    await _store.seedIfEmpty();
    return _store.load();
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['Inbox', 'Today', 'Done'];
    final active = labels[_segment];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
      children: [
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 0, label: Text('Inbox')),
            ButtonSegment(value: 1, label: Text('Today')),
            ButtonSegment(value: 2, label: Text('Done')),
          ],
          selected: {_segment},
          onSelectionChanged: (selection) => setState(() => _segment = selection.first),
        ),
        const SizedBox(height: 18),
        _TasksToolbar(
          onCreateReminder: _showCreateReminder,
          onSeedInbox: _seedDemoInbox,
        ),
        const SizedBox(height: 14),
        if (_segment == 0)
          FutureBuilder<List<InboxItem>>(
            future: _inboxItemsFuture,
            builder: (context, snapshot) {
              final items = snapshot.data ?? const <InboxItem>[];
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (items.isEmpty) {
                return _EmptyStateCard(
                  title: 'Inbox is empty',
                  body: 'Seed the backend inbox to load Gmail-style alerts and approvals.',
                );
              }
              return Column(
                children: [
                  for (final item in items) _InboxItemCard(item: item),
                ],
              );
            },
          )
        else
          FutureBuilder<List<ActionItem>>(
            future: _itemsFuture,
            builder: (context, snapshot) {
              final items = snapshot.data ?? const <ActionItem>[];
              final filtered = items.where((item) => item.bucket == active).toList();
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              return Column(
                children: [
                  for (final item in filtered)
                    _ActionItemCard(
                      item: item,
                      onAdvance: () => _advanceItem(item),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Future<void> _showCreateReminder() async {
    final titleController = TextEditingController();
    final minutesController = TextEditingController(text: '5');

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppPalette.of(context).panel,
      builder: (sheetContext) {
        final palette = AppPalette.of(sheetContext);
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            8,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New reminder',
                style: Theme.of(sheetContext).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleController,
                style: TextStyle(color: palette.primaryText),
                decoration: const InputDecoration(hintText: 'Reminder title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: minutesController,
                keyboardType: TextInputType.number,
                style: TextStyle(color: palette.primaryText),
                decoration: const InputDecoration(
                  hintText: 'Minutes from now',
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: () async {
                  final title = titleController.text.trim();
                  final minutes = int.tryParse(minutesController.text.trim()) ?? 5;
                  if (title.isEmpty) {
                    return;
                  }
                  final scheduledAt = DateTime.now().add(Duration(minutes: minutes));
                  final updated = await _store.createReminder(
                    title: title,
                    scheduledAt: scheduledAt,
                  );
                  final item = updated.first;
                  await NotificationService.instance.scheduleReminder(
                    id: item.id.hashCode & 0x7fffffff,
                    title: item.title,
                    body: item.subtitle,
                    scheduledAt: scheduledAt,
                  );
                  if (!mounted) {
                    return;
                  }
                  setState(() {
                    _itemsFuture = Future.value(updated);
                    _segment = 1;
                  });
                  if (sheetContext.mounted) {
                    final navigator = Navigator.of(sheetContext);
                    if (navigator.canPop()) {
                      navigator.pop();
                    }
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Reminder scheduled for ${item.subtitle}.')),
                  );
                },
                child: const Text('Create reminder'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _advanceItem(ActionItem item) async {
    final nextBucket = switch (item.bucket) {
      'Inbox' => 'Today',
      'Today' => 'Done',
      _ => 'Done',
    };
    final updated = await _store.updateBucket(id: item.id, bucket: nextBucket);
    if (!mounted) {
      return;
    }
    setState(() {
      _itemsFuture = Future.value(updated);
      _segment = switch (nextBucket) {
        'Inbox' => 0,
        'Today' => 1,
        _ => 2,
      };
    });
  }

  Future<void> _seedDemoInbox() async {
    try {
      final response = await http.post(_inboxSeedUri).timeout(const Duration(seconds: 5));
      if (response.statusCode != 200) {
        throw StateError('seed failed');
      }
      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final items = (payload['items'] as List<dynamic>? ?? const [])
          .map((item) => InboxItem.fromJson(item as Map<String, dynamic>))
          .toList();
      if (!mounted) {
        return;
      }
      setState(() {
        _segment = 0;
        _inboxItemsFuture = Future.value(items);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Inbox seeded with ${items.length} demo items.')),
      );
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to seed inbox. Make sure the backend is running.')),
      );
    }
  }
}

class AskSheet extends StatefulWidget {
  const AskSheet({super.key});

  @override
  State<AskSheet> createState() => _AskSheetState();
}

class _AskSheetState extends State<AskSheet> {
  final TextEditingController _controller = TextEditingController(text: 'What did I miss today?');
  bool _isSending = false;
  String? _response;
  List<String> _citations = const [];
  List<String> _suggestedActions = const [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        8,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ask ItRemembers',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            'Try: "What did I miss today?" or "Create a reminder from my inbox."',
            style: TextStyle(color: palette.mutedText),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            maxLines: 4,
            style: TextStyle(color: palette.primaryText),
            decoration: const InputDecoration(
              hintText: 'Ask about notes, reminders, and memory context.',
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.accent,
                    foregroundColor: palette.onAccent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: _isSending ? null : _submit,
                  icon: _isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_rounded),
                  label: Text(_isSending ? 'Sending...' : 'Send'),
                ),
              ),
            ],
          ),
          if (_response != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: palette.panelSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(_response!, style: TextStyle(color: palette.primaryText)),
            ),
            if (_citations.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                'Sources',
                style: TextStyle(
                  color: palette.mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              for (final citation in _citations)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('• $citation', style: TextStyle(color: palette.primaryText)),
                ),
            ],
            if (_suggestedActions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _suggestedActions
                    .map((action) => _QuickChip(label: action))
                    .toList(),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final query = _controller.text.trim();
    if (query.isEmpty) {
      return;
    }

    setState(() {
      _isSending = true;
    });

    final uri = Uri.parse(const String.fromEnvironment(
      'ITREMEMBERS_CHAT_URL',
      defaultValue: 'http://10.0.2.2:8000/chat/ask',
    ));

    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'query': query,
              'user_id': 'demo-user',
              'environment_id': 'personal-env',
            }),
          )
          .timeout(const Duration(seconds: 6));

      if (!mounted) {
        return;
      }

      if (response.statusCode != 200) {
        setState(() {
          _response = 'Backend returned ${response.statusCode}.';
          _citations = const [];
          _suggestedActions = const [];
        });
        return;
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      setState(() {
        _response = payload['answer'] as String? ?? 'No answer returned.';
        _citations = (payload['citations'] as List<dynamic>? ?? const [])
            .map((item) => item.toString())
            .toList();
        _suggestedActions = (payload['suggested_actions'] as List<dynamic>? ?? const [])
            .map((item) => item.toString())
            .toList();
      });
    } on TimeoutException {
      if (!mounted) {
        return;
      }
      setState(() {
        _response = 'The chat request timed out. Make sure the backend is running.';
        _citations = const [];
        _suggestedActions = const [];
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _response = 'Failed to reach the backend chat endpoint.';
        _citations = const [];
        _suggestedActions = const [];
      });
    } finally {
      if (mounted) {
        setState(() {
          _isSending = false;
        });
      }
    }
  }
}

class _ConnectGoogleCard extends StatefulWidget {
  const _ConnectGoogleCard();

  @override
  State<_ConnectGoogleCard> createState() => _ConnectGoogleCardState();
}

class _ConnectGoogleCardState extends State<_ConnectGoogleCard> {
  bool _loading = false;
  String? _state;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: palette.accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.link_rounded, color: palette.accent),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connect Gmail and Calendar',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Start the real Google integration flow for this environment.',
                      style: TextStyle(color: palette.mutedText),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: palette.accent,
              foregroundColor: palette.onAccent,
              minimumSize: const Size.fromHeight(48),
            ),
            onPressed: _loading ? null : _connectGoogle,
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.open_in_new_rounded),
            label: Text(_loading ? 'Connecting...' : 'Connect Google'),
          ),
          if (_state != null) ...[
            const SizedBox(height: 10),
            Text(
              'OAuth state: $_state',
              style: TextStyle(color: palette.mutedText, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _connectGoogle() async {
    setState(() {
      _loading = true;
    });

    final uri = Uri.parse(const String.fromEnvironment(
      'ITREMEMBERS_GOOGLE_START_URL',
      defaultValue: 'http://10.0.2.2:8000/auth/google/start?user_id=demo-user&environment_id=personal-env',
    ));

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 20));
      if (!mounted) {
        return;
      }

      if (response.statusCode != 200) {
        _showSnack('Google auth start failed with ${response.statusCode}.');
        return;
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final authUrl = payload['authorization_url'] as String?;
      final state = payload['state'] as String?;
      setState(() {
        _state = state;
      });

      if (authUrl == null || authUrl.isEmpty) {
        _showSnack('No Google authorization URL returned.');
        return;
      }

      final launched = await launchUrl(
        Uri.parse(authUrl),
        mode: LaunchMode.externalApplication,
      );

      if (!launched && mounted) {
        _showSnack(authUrl);
      }
    } on TimeoutException {
      if (mounted) {
        _showSnack('Google auth request timed out.');
      }
    } catch (_) {
      if (mounted) {
        _showSnack('Failed to start Google auth.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}

class BackendHealthCard extends StatefulWidget {
  const BackendHealthCard({super.key});

  @override
  State<BackendHealthCard> createState() => _BackendHealthCardState();
}

class _BackendHealthCardState extends State<BackendHealthCard> {
  late final Future<_BackendStatus> _status = _loadStatus();

  Future<_BackendStatus> _loadStatus() async {
    final uri = Uri.parse(const String.fromEnvironment(
      'ITREMEMBERS_API_URL',
      defaultValue: 'http://10.0.2.2:8000/health',
    ));

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 3));
      if (response.statusCode != 200) {
        return _BackendStatus.offline('Backend returned ${response.statusCode}.');
      }
      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      return _BackendStatus.online(payload['service'] as String? ?? 'itremembers-api');
    } on TimeoutException {
      return _BackendStatus.offline('Backend timeout. Start FastAPI on port 8000.');
    } catch (_) {
      return _BackendStatus.offline('Backend unreachable. Run uvicorn app.main:app --reload --port 8000.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_BackendStatus>(
      future: _status,
      builder: (context, snapshot) {
        final status = snapshot.data ?? _BackendStatus.loading();
        final palette = AppPalette.of(context);
        final color = switch (status.kind) {
          _BackendStatusKind.online => palette.accent,
          _BackendStatusKind.offline => const Color(0xFFF59E0B),
          _BackendStatusKind.loading => const Color(0xFF94A3B8),
        };

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: palette.panel,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: palette.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: palette.isDark ? 0.18 : 0.06),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.memory_rounded, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      status.detail,
                      style: TextStyle(color: palette.mutedText, height: 1.35),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _EnvironmentChip extends StatelessWidget {
  const _EnvironmentChip({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: palette.panelSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.person_rounded, size: 18, color: palette.accent),
          const SizedBox(width: 8),
          Text(
            name,
            style: TextStyle(
              color: palette.isDark ? palette.accent : palette.primaryText,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({required this.label, this.onTap});

  final String label;
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return ActionChip(
      onPressed: onTap == null ? null : () => onTap!.call(),
      backgroundColor: palette.panelSoft,
      side: BorderSide(color: palette.border),
      label: Text(
        label,
        style: TextStyle(color: palette.primaryText, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _PrivateNotesToolbar extends StatelessWidget {
  const _PrivateNotesToolbar({
    required this.onAddNote,
    required this.onRequestPermission,
    required this.onScheduleTestReminder,
  });

  final Future<void> Function() onAddNote;
  final Future<void> Function() onRequestPermission;
  final Future<void> Function() onScheduleTestReminder;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _QuickChip(label: 'Add note', onTap: onAddNote),
        _QuickChip(label: 'Enable notifications', onTap: onRequestPermission),
        _QuickChip(label: 'Test reminder', onTap: onScheduleTestReminder),
      ],
    );
  }
}

class _SmartNotesToolbar extends StatelessWidget {
  const _SmartNotesToolbar({
    required this.onAddSmartNote,
    required this.onAddJournalEntry,
  });

  final Future<void> Function() onAddSmartNote;
  final Future<void> Function() onAddJournalEntry;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _QuickChip(label: 'Add smart note', onTap: onAddSmartNote),
        _QuickChip(label: 'Add journal', onTap: onAddJournalEntry),
        const _QuickChip(label: 'Find insights'),
      ],
    );
  }
}

class _PrivateNoteCard extends StatelessWidget {
  const _PrivateNoteCard({
    required this.note,
    required this.onTogglePin,
  });

  final PrivateNote note;
  final VoidCallback onTogglePin;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                note.isPinned ? 'Pinned private note' : 'Local only',
                style: TextStyle(
                  color: note.isPinned ? palette.accent : palette.mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: onTogglePin,
                icon: Icon(
                  note.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                  color: note.isPinned ? palette.accent : palette.mutedText,
                ),
                tooltip: note.isPinned ? 'Unpin note' : 'Pin note',
              ),
            ],
          ),
          Text(
            note.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            note.body,
            style: TextStyle(color: palette.primaryText, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _MemoryCard extends StatelessWidget {
  const _MemoryCard({
    required this.title,
    required this.subtitle,
    required this.body,
    this.prompt,
  });

  final String title;
  final String subtitle;
  final String body;
  final String? prompt;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          Text(
            subtitle,
            style: TextStyle(
              color: palette.accent,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Text(body, style: TextStyle(color: palette.primaryText, height: 1.45)),
          if (prompt != null) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: palette.panelSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                prompt!,
                style: TextStyle(color: palette.primaryText, height: 1.35),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TasksToolbar extends StatelessWidget {
  const _TasksToolbar({
    required this.onCreateReminder,
    required this.onSeedInbox,
  });

  final Future<void> Function() onCreateReminder;
  final Future<void> Function() onSeedInbox;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _QuickChip(label: 'Seed inbox', onTap: onSeedInbox),
        _QuickChip(label: 'Create reminder', onTap: onCreateReminder),
      ],
    );
  }
}

class _InboxItemCard extends StatelessWidget {
  const _InboxItemCard({required this.item});

  final InboxItem item;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: palette.accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(_iconForKind(item.kind), color: palette.accent),
        ),
        title: Text(item.title, style: TextStyle(color: palette.primaryText)),
        subtitle: Text(item.summary, style: TextStyle(color: palette.mutedText)),
        trailing: Text(
          item.sourceType.toUpperCase(),
          style: TextStyle(
            color: palette.accent,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  IconData _iconForKind(String kind) {
    return switch (kind) {
      'approval' => Icons.notification_important_outlined,
      'suggested_action' => Icons.auto_awesome_rounded,
      _ => Icons.mark_email_unread_outlined,
    };
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(body, style: TextStyle(color: palette.mutedText, height: 1.4)),
        ],
      ),
    );
  }
}

class _ActionItemCard extends StatelessWidget {
  const _ActionItemCard({
    required this.item,
    required this.onAdvance,
  });

  final ActionItem item;
  final Future<void> Function() onAdvance;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: palette.panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: palette.border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: palette.accent.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(_iconForKind(item.kind), color: palette.accent),
        ),
        title: Text(item.title, style: TextStyle(color: palette.primaryText)),
        subtitle: Text(item.subtitle, style: TextStyle(color: palette.mutedText)),
        trailing: IconButton(
          onPressed: () => onAdvance.call(),
          icon: Icon(Icons.chevron_right, color: palette.mutedText),
          tooltip: item.bucket == 'Inbox'
              ? 'Move to Today'
              : item.bucket == 'Today'
                  ? 'Mark done'
                  : 'Done',
        ),
      ),
    );
  }

  IconData _iconForKind(String kind) {
    return switch (kind) {
      'reminder' => Icons.alarm,
      'approval' => Icons.notification_important_outlined,
      'alert' => Icons.mark_email_unread_outlined,
      _ => Icons.check_circle_outline,
    };
  }
}

enum _BackendStatusKind { loading, online, offline }

class _BackendStatus {
  const _BackendStatus._(this.kind, this.title, this.detail);

  factory _BackendStatus.loading() => const _BackendStatus._(
        _BackendStatusKind.loading,
        'Checking backend',
        'Looking for the local API on port 8000.',
      );

  factory _BackendStatus.online(String service) => _BackendStatus._(
        _BackendStatusKind.online,
        'Backend connected',
        '$service is reachable from the app shell.',
      );

  factory _BackendStatus.offline(String detail) => _BackendStatus._(
        _BackendStatusKind.offline,
        'Backend offline',
        detail,
      );

  final _BackendStatusKind kind;
  final String title;
  final String detail;
}

class AppPalette {
  const AppPalette({
    required this.isDark,
    required this.background,
    required this.backgroundSoft,
    required this.panel,
    required this.panelSoft,
    required this.border,
    required this.accent,
    required this.onAccent,
    required this.primaryText,
    required this.mutedText,
  });

  final bool isDark;
  final Color background;
  final Color backgroundSoft;
  final Color panel;
  final Color panelSoft;
  final Color border;
  final Color accent;
  final Color onAccent;
  final Color primaryText;
  final Color mutedText;

  static AppPalette of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return const AppPalette(
        isDark: true,
        background: Color(0xFF0B0C0F),
        backgroundSoft: Color(0xFF12141A),
        panel: Color(0xFF191B21),
        panelSoft: Color(0xFF23262D),
        border: Color(0xFF2E333B),
        accent: Color(0xFF6AF7A3),
        onAccent: Color(0xFF0B0C0F),
        primaryText: Colors.white,
        mutedText: Color(0xFF9DA3AE),
      );
    }

    return const AppPalette(
      isDark: false,
      background: Color(0xFFF3EFE5),
      backgroundSoft: Color(0xFFECE7DB),
      panel: Color(0xFFF8FBFA),
      panelSoft: Color(0xFFE8F1ED),
      border: Color(0xFFD3DDD8),
      accent: Color(0xFF0F766E),
      onAccent: Colors.white,
      primaryText: Color(0xFF172026),
      mutedText: Color(0xFF51606D),
    );
  }
}
