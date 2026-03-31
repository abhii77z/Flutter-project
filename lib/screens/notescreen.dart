// ─────────────────────────────────────────────────────────────────────────────
//  notes_screen.dart
//  Requires in pubspec.yaml:
//    flutter_local_notifications: ^17.0.0
//    timezone: ^0.9.4
//
//  Android: add 5 mp3/ogg files to  android/app/src/main/res/raw/
//    alarm_chime.mp3 | alarm_bell.mp3 | alarm_digital.mp3
//    alarm_gentle.mp3 | alarm_pulse.mp3
//
//  In your main.dart / app init call:
//    await NotificationService.init();
// ─────────────────────────────────────────────────────────────────────────────

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzData;
import '../widgets/logo_app_bar.dart';
import '../theme/design_tokens.dart';

// ─── 5 Built-in Sounds ────────────────────────────────────────────────────────
class AppSound {
  final String id;           // raw resource name (no extension)
  final String label;        // display name
  final IconData icon;

  const AppSound({required this.id, required this.label, required this.icon});
}

const List<AppSound> kBuiltInSounds = [
  AppSound(id: 'alarm_chime',   label: 'Chime',    icon: Icons.music_note_rounded),
  AppSound(id: 'alarm_bell',    label: 'Bell',     icon: Icons.notifications_rounded),
  AppSound(id: 'alarm_digital', label: 'Digital',  icon: Icons.sensors_rounded),
  AppSound(id: 'alarm_gentle',  label: 'Gentle',   icon: Icons.self_improvement_rounded),
  AppSound(id: 'alarm_pulse',   label: 'Pulse',    icon: Icons.graphic_eq_rounded),
];

// ─── Notification Service ─────────────────────────────────────────────────────
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tzData.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iOS     = DarwinInitializationSettings(requestAlertPermission: true,
                                                  requestSoundPermission: true,
                                                  requestBadgePermission: true);
    await _plugin.initialize(const InitializationSettings(android: android, iOS: iOS));

    // Create one notification channel per sound on Android
    if (!kIsWeb && Platform.isAndroid) {
      for (final s in kBuiltInSounds) {
        final channel = AndroidNotificationChannel(
          'notes_reminder_${s.id}',
          'Notes – ${s.label}',
          description: 'Note reminders with ${s.label} sound',
          importance: Importance.high,
          sound: RawResourceAndroidNotificationSound(s.id),
          playSound: true,
        );
        await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(channel);
      }
    }
  }

  static Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required DateTime when,
    required AppSound sound,
  }) async {
    final scheduledTime = tz.TZDateTime.from(when, tz.local);

    final androidDetails = AndroidNotificationDetails(
      'notes_reminder_${sound.id}',
      'Notes – ${sound.label}',
      channelDescription: 'Note reminders',
      importance: Importance.high,
      priority: Priority.high,
      sound: RawResourceAndroidNotificationSound(sound.id),
      playSound: true,
    );

    final iOSDetails = DarwinNotificationDetails(
      sound: '${sound.id}.mp3',
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    if (kIsWeb) return; // Notifications not supported on web in this setup

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTime,
      NotificationDetails(android: androidDetails, iOS: iOSDetails),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancel(int id) => _plugin.cancel(id);
}

// ─── NotesScreen ──────────────────────────────────────────────────────────────
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final Box _box        = Hive.box('notesBox');
  DateTime _selectedDate = DateTime.now();

  static const List<String> _emojis =
      ['🍓', '🍎', '🍌', '🍇', '🍊', '🍋', '🍑', '🍍'];

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // ── Note CRUD ───────────────────────────────────────────────────────────────

  List<Map<String, dynamic>> _notesForDate() {
    final key = _dateKey(_selectedDate);
    final raw = _box.get(key);

    if (raw == null) {
      final oldList = _box.get('myNotesList');
      if (oldList != null && oldList is List) {
        final filtered = (oldList as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .where((n) => n['date'] == key)
            .toList();
        if (filtered.isNotEmpty) {
          _box.put(key, filtered);
          return filtered;
        }
      }
      return [];
    }

    final list = (raw as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    list.sort((a, b) {
      final ap = a['pinned'] as bool? ?? false;
      final bp = b['pinned'] as bool? ?? false;
      if (ap && !bp) return -1;
      if (!ap && bp) return 1;
      return 0;
    });
    return list;
  }

  int _uniqueNoteId(Map<String, dynamic> note) =>
      '${note['date']}_${note['emoji']}_${note['text']}'.hashCode.abs();

  void _togglePin(int index) {
    final key    = _dateKey(_selectedDate);
    final sorted = _notesForDate();
    final target = sorted[index];
    final raw    = _box.get(key);
    if (raw == null) return;

    final stored = (raw as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    for (final note in stored) {
      if (note['text'] == target['text'] && note['emoji'] == target['emoji']) {
        note['pinned'] = !(note['pinned'] as bool? ?? false);
        break;
      }
    }
    _box.put(key, stored);
    setState(() {});
  }

  void _addNote(String text, DateTime? reminderTime, AppSound? sound) {
    final key = _dateKey(_selectedDate);
    final raw = _box.get(key) ?? [];
    final list = (raw as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final note = {
      'text':         text,
      'date':         key,
      'emoji':        _emojis[list.length % _emojis.length],
      'pinned':       false,
      'reminderTime': reminderTime?.toIso8601String(),
      'soundId':      sound?.id,
    };
    list.add(note);
    _box.put(key, list);

    if (reminderTime != null && sound != null) {
      NotificationService.schedule(
        id:    _uniqueNoteId(note),
        title: '📝 NOTE REMINDER',
        body:  text,
        when:  reminderTime,
        sound: sound,
      );
    }
    setState(() {});
  }

  void _editNote(int sortedIndex, String newText, DateTime? reminderTime, AppSound? sound) {
    final key    = _dateKey(_selectedDate);
    final sorted = _notesForDate();
    final target = sorted[sortedIndex];
    final oldId  = _uniqueNoteId(target);
    final raw    = _box.get(key);
    if (raw == null) return;

    final stored = (raw as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    for (final note in stored) {
      if (note['text'] == target['text'] && note['emoji'] == target['emoji']) {
        note['text']         = newText;
        note['reminderTime'] = reminderTime?.toIso8601String();
        note['soundId']      = sound?.id;
        break;
      }
    }
    _box.put(key, stored);
    NotificationService.cancel(oldId);

    if (reminderTime != null && sound != null) {
      final updated = stored.firstWhere(
        (n) => n['text'] == newText && n['emoji'] == target['emoji'],
        orElse: () => target,
      );
      NotificationService.schedule(
        id:    _uniqueNoteId(updated),
        title: '📝 NOTE REMINDER',
        body:  newText,
        when:  reminderTime,
        sound: sound,
      );
    }
    setState(() {});
  }

  void _deleteNote(int sortedIndex) {
    final key    = _dateKey(_selectedDate);
    final sorted = _notesForDate();
    final target = sorted[sortedIndex];
    final raw    = _box.get(key);
    if (raw == null) return;

    final stored = (raw as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
    stored.removeWhere(
        (n) => n['text'] == target['text'] && n['emoji'] == target['emoji']);
    _box.put(key, stored);
    NotificationService.cancel(_uniqueNoteId(target));
    setState(() {});
  }

  // ── Dialogs ─────────────────────────────────────────────────────────────────

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (_) => _NoteFormDialog(
        title: 'NEW NOTE',
        onSave: (text, time, sound) {
          _addNote(text, time, sound);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _showEditDialog(int sortedIndex, Map<String, dynamic> note) {
    final existingTime = note['reminderTime'] != null
        ? DateTime.tryParse(note['reminderTime'] as String)
        : null;
    final existingSound = note['soundId'] != null
        ? kBuiltInSounds.firstWhere(
            (s) => s.id == note['soundId'],
            orElse: () => kBuiltInSounds.first,
          )
        : null;

    showDialog(
      context: context,
      builder: (_) => _NoteFormDialog(
        title:         'EDIT NOTE',
        initialText:   note['text'] as String?,
        initialTime:   existingTime,
        initialSound:  existingSound,
        onSave: (text, time, sound) {
          _editNote(sortedIndex, text, time, sound);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _confirmDelete(int sortedIndex) {
    showDialog(
      context: context,
      builder: (_) => PrecisionDialog(
        title:    'DELETE NOTE',
        children: const [
          Text('REMOVE THIS ENTRY PERMANENTLY?',
              style: TextStyle(color: labelColor, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w500)),
        ],
        onConfirm: () {
          _deleteNote(sortedIndex);
          Navigator.pop(context);
        },
      ),
    );
  }

  // ── Date helpers ────────────────────────────────────────────────────────────

  void _prevDay() =>
      setState(() => _selectedDate = _selectedDate.subtract(const Duration(days: 1)));
  void _nextDay() =>
      setState(() => _selectedDate = _selectedDate.add(const Duration(days: 1)));

  String _formattedDate() {
    final now  = DateTime.now();
    final key  = _dateKey(_selectedDate);
    if (key == _dateKey(now)) return 'TODAY';
    if (key == _dateKey(now.subtract(const Duration(days: 1)))) return 'YESTERDAY';
    const m = ['JAN','FEB','MAR','APR','MAY','JUN','JUL','AUG','SEP','OCT','NOV','DEC'];
    return '${m[_selectedDate.month - 1]} ${_selectedDate.day}, ${_selectedDate.year}';
  }

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final notes       = _notesForDate();
    final hasPinned   = notes.any((n) => n['pinned'] as bool? ?? false);
    final hasUnpinned = notes.any((n) => !(n['pinned'] as bool? ?? false));

    return Scaffold(
      backgroundColor: bgColor,
      appBar: const LogoAppBar(title: 'Notes', showBackButton: false),
      body: Column(
        children: [
          _dateNavigator(),
          Expanded(
            child: notes.isEmpty
                ? const Center(
                    child: Text('NO NOTES YET.\nTAP + TO ADD ONE.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: labelColor, fontSize: 11, letterSpacing: 2.0, fontWeight: FontWeight.bold)),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(18, 10, 18, 100),
                    children: [
                      if (hasPinned) ...[
                        _sectionHeader('PINNED', Icons.push_pin_rounded),
                        ...notes.asMap().entries
                            .where((e) => e.value['pinned'] as bool? ?? false)
                            .map((e) => _NoteLogCard(
                                  note:     e.value,
                                  onPin:    () => _togglePin(e.key),
                                  onEdit:   () => _showEditDialog(e.key, e.value),
                                  onDelete: () => _confirmDelete(e.key),
                                )),
                      ],
                      if (hasUnpinned) ...[
                        if (hasPinned) _sectionHeader('ALL NOTES', Icons.notes_rounded),
                        ...notes.asMap().entries
                            .where((e) => !(e.value['pinned'] as bool? ?? false))
                            .map((e) => _NoteLogCard(
                                  note:     e.value,
                                  onPin:    () => _togglePin(e.key),
                                  onEdit:   () => _showEditDialog(e.key, e.value),
                                  onDelete: () => _confirmDelete(e.key),
                                )),
                      ],
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: accentColor,
        onPressed:       _showAddDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _dateNavigator() {
    return Container(
      height: 50,
      decoration: const BoxDecoration(
        color:  surfaceColor,
        border: Border(bottom: BorderSide(color: borderColor, width: 1)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(icon: const Icon(Icons.chevron_left,  color: textSecondary, size: 28), onPressed: _prevDay),
          Text(_formattedDate(),
              style: const TextStyle(color: textPrimary, fontSize: 13, letterSpacing: 1.5, fontWeight: FontWeight.w800)),
          IconButton(icon: const Icon(Icons.chevron_right, color: textSecondary, size: 28), onPressed: _nextDay),
        ],
      ),
    );
  }

  Widget _sectionHeader(String label, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 10, left: 4),
      child: Row(children: [
        Icon(icon, size: 12, color: accentColor),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: labelColor, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 2.0)),
      ]),
    );
  }
}

// ─── Note Form Dialog (Add / Edit) ────────────────────────────────────────────
class _NoteFormDialog extends StatefulWidget {
  final String             title;
  final String?            initialText;
  final DateTime?          initialTime;
  final AppSound?          initialSound;
  final void Function(String text, DateTime? time, AppSound? sound) onSave;

  const _NoteFormDialog({
    required this.title,
    required this.onSave,
    this.initialText,
    this.initialTime,
    this.initialSound,
  });

  @override
  State<_NoteFormDialog> createState() => _NoteFormDialogState();
}

class _NoteFormDialogState extends State<_NoteFormDialog> {
  late TextEditingController _ctrl;
  DateTime?  _reminderTime;
  AppSound?  _selectedSound;
  bool       _reminderExpanded = false;

  @override
  void initState() {
    super.initState();
    _ctrl          = TextEditingController(text: widget.initialText ?? '');
    _reminderTime  = widget.initialTime;
    _selectedSound = widget.initialSound ?? kBuiltInSounds.first;
    _reminderExpanded = widget.initialTime != null;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final now     = DateTime.now();
    final initial = TimeOfDay.fromDateTime(_reminderTime ?? now.add(const Duration(hours: 1)));

    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary:   accentColor,
            surface:   surfaceColor,
            onSurface: textPrimary,
          ),
          dialogBackgroundColor: const Color(0xFF141414),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() {
        final base = _reminderTime ?? now;
        _reminderTime = DateTime(base.year, base.month, base.day, picked.hour, picked.minute);
      });
    }
  }

  Future<void> _pickDate() async {
    final now    = DateTime.now();
    final picked = await showDatePicker(
      context:      context,
      initialDate:  _reminderTime ?? now,
      firstDate:    now,
      lastDate:     now.add(const Duration(days: 365)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary:   accentColor,
            surface:   surfaceColor,
            onSurface: textPrimary,
          ),
          dialogBackgroundColor: const Color(0xFF141414),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() {
        final t = _reminderTime ?? now;
        _reminderTime = DateTime(picked.year, picked.month, picked.day, t.hour, t.minute);
      });
    }
  }

  String _formatReminder() {
    if (_reminderTime == null) return 'SET TIME';
    final h  = _reminderTime!.hour.toString().padLeft(2, '0');
    final m  = _reminderTime!.minute.toString().padLeft(2, '0');
    final mn = ['JAN','FEB','MAR','APR','MAY','JUN','JUL','AUG','SEP','OCT','NOV','DEC'];
    return '${mn[_reminderTime!.month-1]} ${_reminderTime!.day}  ·  $h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF141414),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: borderColor, width: 1),
      ),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Dialog title
            Text(widget.title,
                style: const TextStyle(color: textPrimary, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 2.0)),
            const SizedBox(height: 18),

            // ── Note text field
            TextField(
              controller: _ctrl,
              autofocus:  true,
              maxLines:   5,
              minLines:   2,
              style: const TextStyle(color: textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
              decoration: InputDecoration(
                hintText:  'WRITE YOUR NOTE HERE…',
                hintStyle: const TextStyle(color: labelColor, fontSize: 11, letterSpacing: 1.5),
                filled:    true,
                fillColor: surface2Color,
                border:        OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: borderColor)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: borderColor)),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: accentColor)),
              ),
            ),

            const SizedBox(height: 20),
            const Divider(color: borderColor, thickness: 1),
            const SizedBox(height: 16),

            // ── Reminder toggle row
            GestureDetector(
              onTap: () => setState(() => _reminderExpanded = !_reminderExpanded),
              child: Row(
                children: [
                  Container(
                    width: 34, height: 34,
                    decoration: BoxDecoration(
                      color: _reminderExpanded ? const Color(0xFF1A0808) : surface2Color,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _reminderExpanded ? accentColor.withOpacity(0.5) : borderColor),
                    ),
                    child: Icon(Icons.alarm_rounded,
                        size: 16, color: _reminderExpanded ? accentColor : labelColor),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('SET REMINDER',
                        style: TextStyle(color: textSecondary, fontSize: 11, letterSpacing: 1.8, fontWeight: FontWeight.w700)),
                  ),
                  Icon(_reminderExpanded ? Icons.expand_less : Icons.expand_more,
                      color: labelColor, size: 20),
                ],
              ),
            ),

            // ── Reminder expanded panel
            if (_reminderExpanded) ...[
              const SizedBox(height: 18),

              // Date + Time row
              Row(children: [
                // Date button
                Expanded(
                  child: _compactButton(
                    icon:    Icons.calendar_today_rounded,
                    label:   _reminderTime != null
                        ? '${["JAN","FEB","MAR","APR","MAY","JUN","JUL","AUG","SEP","OCT","NOV","DEC"][_reminderTime!.month-1]} ${_reminderTime!.day}'
                        : 'DATE',
                    onTap:   _pickDate,
                    isSet:   _reminderTime != null,
                  ),
                ),
                const SizedBox(width: 10),
                // Time button
                Expanded(
                  child: _compactButton(
                    icon:  Icons.access_time_rounded,
                    label: _reminderTime != null
                        ? '${_reminderTime!.hour.toString().padLeft(2,'0')}:${_reminderTime!.minute.toString().padLeft(2,'0')}'
                        : 'TIME',
                    onTap: _pickTime,
                    isSet: _reminderTime != null,
                  ),
                ),
              ]),

              const SizedBox(height: 16),

              // Section label
              const Text('ALERT SOUND',
                  style: TextStyle(color: labelColor, fontSize: 10, letterSpacing: 2.0, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),

              // ── 5 sound chips
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kBuiltInSounds.map((s) {
                  final selected = _selectedSound?.id == s.id;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedSound = s),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color:        selected ? const Color(0xFF1A0808) : surface2Color,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? accentColor.withOpacity(0.7) : borderColor,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(s.icon, size: 13, color: selected ? accentColor : labelColor),
                          const SizedBox(width: 6),
                          Text(s.label,
                              style: TextStyle(
                                color:      selected ? accentColor : textSecondary,
                                fontSize:   11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2,
                              )),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              if (_reminderTime != null) ...[
                const SizedBox(height: 14),
                // Reminder summary chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0D1A0D),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF2A5A2A), width: 1),
                  ),
                  child: Row(children: [
                    const Icon(Icons.check_circle_outline_rounded, size: 13, color: Color(0xFF4CAF79)),
                    const SizedBox(width: 8),
                    Text('REMINDER SET  ·  ${_formatReminder()}  ·  ${_selectedSound?.label.toUpperCase() ?? ""}',
                        style: const TextStyle(color: Color(0xFF4CAF79), fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
                  ]),
                ),
              ],

              // Clear reminder
              if (_reminderTime != null) ...[
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: () => setState(() => _reminderTime = null),
                  child: const Text('CLEAR REMINDER',
                      style: TextStyle(color: labelColor, fontSize: 10, letterSpacing: 1.5,
                          decoration: TextDecoration.underline, decorationColor: labelColor)),
                ),
              ],
            ],

            const SizedBox(height: 22),

            // ── Action buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CANCEL',
                      style: TextStyle(color: labelColor, fontSize: 11, letterSpacing: 1.5)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                  ),
                  onPressed: () {
                    if (_ctrl.text.trim().isNotEmpty) {
                      widget.onSave(
                        _ctrl.text.trim(),
                        _reminderExpanded ? _reminderTime : null,
                        (_reminderExpanded && _reminderTime != null) ? _selectedSound : null,
                      );
                    }
                  },
                  child: const Text('SAVE',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.8)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _compactButton({required IconData icon, required String label, required VoidCallback onTap, bool isSet = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: isSet ? const Color(0xFF1A0808) : surface2Color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: isSet ? accentColor.withOpacity(0.4) : borderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: isSet ? accentColor : labelColor),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                  color:      isSet ? accentColor : labelColor,
                  fontSize:   11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                )),
          ],
        ),
      ),
    );
  }
}

// ─── Note Card ────────────────────────────────────────────────────────────────
class _NoteLogCard extends StatelessWidget {
  final Map<String, dynamic> note;
  final VoidCallback onPin;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _NoteLogCard({
    required this.note,
    required this.onPin,
    required this.onEdit,
    required this.onDelete,
  });

  String? _formattedReminder() {
    final raw = note['reminderTime'] as String?;
    if (raw == null) return null;
    final dt = DateTime.tryParse(raw);
    if (dt == null) return null;
    final h  = dt.hour.toString().padLeft(2, '0');
    final m  = dt.minute.toString().padLeft(2, '0');
    const mn = ['JAN','FEB','MAR','APR','MAY','JUN','JUL','AUG','SEP','OCT','NOV','DEC'];
    return '${mn[dt.month-1]} ${dt.day}  $h:$m';
  }

  @override
  Widget build(BuildContext context) {
    final isPinned   = note['pinned'] as bool? ?? false;
    final reminder   = _formattedReminder();
    final soundId    = note['soundId'] as String?;
    final sound      = soundId != null
        ? kBuiltInSounds.firstWhere((s) => s.id == soundId, orElse: () => kBuiltInSounds.first)
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color:         surfaceColor,
        borderRadius:  BorderRadius.circular(16),
        border: Border.all(
          color: isPinned ? accentColor.withOpacity(0.5) : borderColor,
          width: isPinned ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Emoji avatar
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(color: surface2Color, borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text(note['emoji'] as String? ?? '📝', style: const TextStyle(fontSize: 20))),
              ),
              const SizedBox(width: 14),
              // Note text
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    note['text'] as String? ?? '',
                    style: const TextStyle(color: textPrimary, fontSize: 14, height: 1.5, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
              // Pin + menu
              Column(children: [
                IconButton(
                  icon: Icon(isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                      color: isPinned ? accentColor : labelColor, size: 18),
                  onPressed: onPin,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: labelColor, size: 18),
                  color: const Color(0xFF1A1A1A),
                  onSelected: (v) {
                    if (v == 'edit')   onEdit();
                    if (v == 'delete') onDelete();
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit',
                        child: Text('EDIT',   style: TextStyle(color: textPrimary, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
                    const PopupMenuItem(value: 'delete',
                        child: Text('DELETE', style: TextStyle(color: accentColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.2))),
                  ],
                ),
              ]),
            ],
          ),

          // ── Reminder badge (shown only when a reminder is set)
          if (reminder != null) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFF0E0E0E),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: accentColor.withOpacity(0.25), width: 1),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.alarm_rounded, size: 11, color: accentColor),
                  const SizedBox(width: 6),
                  Text(reminder,
                      style: const TextStyle(color: accentColor, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
                  if (sound != null) ...[
                    const SizedBox(width: 8),
                    Container(width: 1, height: 10, color: accentColor.withOpacity(0.3)),
                    const SizedBox(width: 8),
                    Icon(sound.icon, size: 11, color: accentColor.withOpacity(0.7)),
                    const SizedBox(width: 4),
                    Text(sound.label.toUpperCase(),
                        style: TextStyle(color: accentColor.withOpacity(0.7), fontSize: 10, letterSpacing: 1.0, fontWeight: FontWeight.w600)),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}