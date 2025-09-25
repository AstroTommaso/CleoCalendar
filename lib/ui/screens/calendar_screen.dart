import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../state/app_state.dart';
import '../../app_theme.dart';
import '../../models.dart';
import 'lesson_editor_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime focusedDay = DateTime.now();
  DateTime? selectedDay;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final lessons = app.lessons;
    Map<DateTime, List<Lesson>> events = {};
    for (final l in lessons) {
      final day = DateTime(l.start.year, l.start.month, l.start.day);
      events.putIfAbsent(day, () => []).add(l);
    }

    Color colorFor(Lesson l) {
      if (l.source == LessonSource.tutornow) return AppTheme.blueDark;
      final st = app.students.firstWhere(
        (s) => s.id == l.studentId,
        orElse: () => Student(
          id: 'x',
          name: 'Privato',
          color: AppTheme.peach,
        ),
      );
      return st.color;
    }

    final dayEvents = events[selectedDay == null
            ? DateTime(focusedDay.year, focusedDay.month, focusedDay.day)
            : DateTime(selectedDay!.year, selectedDay!.month, selectedDay!.day)] ??
        [];

    return Scaffold(
      appBar: AppBar(title: const Text('Calendario')),
      body: Column(
        children: [
          TableCalendar<Lesson>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2099, 12, 31),
            focusedDay: focusedDay,
            selectedDayPredicate: (d) => isSameDay(selectedDay, d),
            eventLoader: (day) =>
                events[DateTime(day.year, day.month, day.day)] ?? [],
            onDaySelected: (selected, focused) {
              setState(() {
                selectedDay = selected;
                focusedDay = focused;
              });
            },
            calendarStyle: const CalendarStyle(outsideDaysVisible: false),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: dayEvents.length,
              itemBuilder: (_, i) {
                final l = dayEvents[i];
                final time =
                    '${DateFormat.Hm().format(l.start)} - ${DateFormat.Hm().format(l.end)}';

                return ListTile(
                  leading: CircleAvatar(backgroundColor: colorFor(l)),
                  title: Text(l.title),
                  subtitle: Text(time),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'edit') {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => LessonEditorScreen(existing: l),
                          ),
                        );
                      } else if (value == 'delete') {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Conferma eliminazione'),
                            content: Text('Vuoi cancellare "${l.title}"?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: const Text('Annulla'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text('Elimina'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) {
                          await app.deleteLesson(l.id);
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Lezione "${l.title}" eliminata'),
                              ),
                            );
                          }
                        }
                      }
                    },
                    itemBuilder: (ctx) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 18),
                            SizedBox(width: 8),
                            Text('Modifica'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 18),
                            SizedBox(width: 8),
                            Text('Elimina'),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
