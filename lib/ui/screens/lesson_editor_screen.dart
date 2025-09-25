import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../models.dart';
import '../../services/id.dart';
import '../../app_theme.dart';
import '../../services/notification_service.dart';

class LessonEditorScreen extends StatefulWidget {
  final Lesson? existing;
  const LessonEditorScreen({super.key, this.existing});

  @override
  State<LessonEditorScreen> createState() => _LessonEditorScreenState();
}

class _LessonEditorScreenState extends State<LessonEditorScreen> {
  final titleCtrl = TextEditingController();
  DateTime start = DateTime.now();
  DateTime end = DateTime.now().add(const Duration(hours: 1));
  LessonSource source = LessonSource.tutornow;
  String? studentId;
  String? meetLink;

  @override
  void initState() {
    super.initState();
    final l = widget.existing;
    if (l != null) {
      titleCtrl.text = l.title;
      start = l.start;
      end = l.end;
      source = l.source;
      studentId = l.studentId;
      meetLink = l.meetLink;
    }
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Nuova lezione' : 'Modifica lezione'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: titleCtrl,
            decoration: const InputDecoration(labelText: 'Titolo'),
          ),
          const SizedBox(height: 12),
          _DateTimeField(
            label: 'Inizio',
            value: start,
            onPick: (d) => setState(() => start = d),
          ),
          _DateTimeField(
            label: 'Fine',
            value: end,
            onPick: (d) => setState(() => end = d),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<LessonSource>(
            value: source,
            items: const [
              DropdownMenuItem(value: LessonSource.tutornow, child: Text('TutorNow (blu)')),
              DropdownMenuItem(value: LessonSource.private, child: Text('Privata')),
            ],
            onChanged: (v) => setState(() => source = v!),
          ),
          if (source == LessonSource.private)
            DropdownButtonFormField<String>(
              value: studentId,
              hint: const Text('Studente'),
              items: app.students
                  .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
                  .toList(),
              onChanged: (v) => setState(() => studentId = v),
            ),
          const SizedBox(height: 12),
          TextField(
            decoration: const InputDecoration(labelText: 'Link Meet (opzionale)'),
            onChanged: (v) => meetLink = v,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);

          final lesson = Lesson(
            id: widget.existing?.id ?? rid(),
            title: titleCtrl.text.trim(),
            start: start,
            end: end,
            source: source,
            studentId: studentId,
            meetLink: meetLink,
          );

          if (widget.existing == null) {
            await app.addLesson(lesson);
            // 🔔 Programma la notifica 30 minuti prima
            await NotificationService.scheduleLessonNotification(
              id: lesson.id,
              title: lesson.title,
              start: lesson.start,
            );
          } else {
            await app.updateLesson(lesson);
            // 🔔 Aggiorna notifica (cancella + riprogramma)
            await NotificationService.cancelLessonNotification(lesson.id);
            await NotificationService.scheduleLessonNotification(
              id: lesson.id,
              title: lesson.title,
              start: lesson.start,
            );
          }

          if (!mounted) return;
          messenger.showSnackBar(
            SnackBar(
              content: Text(widget.existing == null
                  ? '📅 Lezione creata (notifica programmata)'
                  : '✏️ Lezione aggiornata (notifica aggiornata)'),
              backgroundColor: AppTheme.pinkLight,
            ),
          );
          Navigator.pop(context);
        },
        icon: const Icon(Icons.save),
        label: const Text('Salva'),
        backgroundColor: AppTheme.blueDark,
      ),
    );
  }
}

class _DateTimeField extends StatelessWidget {
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onPick;

  const _DateTimeField({
    required this.label,
    required this.value,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(DateFormat.yMMMd().add_Hm().format(value)),
      trailing: IconButton(
        icon: const Icon(Icons.calendar_today),
        color: AppTheme.blueLight,
        onPressed: () async {
          final date = await showDatePicker(
            context: context,
            initialDate: value,
            firstDate: DateTime(2020),
            lastDate: DateTime(2100),
          );
          if (date == null) return;
          final time = await showTimePicker(
            context: context,
            initialTime: TimeOfDay.fromDateTime(value),
          );
          if (time == null) return;
          onPick(DateTime(date.year, date.month, date.day, time.hour, time.minute));
        },
      ),
    );
  }
}
