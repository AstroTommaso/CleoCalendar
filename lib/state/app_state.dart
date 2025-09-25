import 'package:flutter/material.dart';
import '../models.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class AppState extends ChangeNotifier {
  final StorageService storage;
  bool ready = false;

  List<Student> students = [];
  List<Lesson> lessons = [];
  List<Note> notes = [];

  AppState(this.storage);

  Future<void> bootstrap() async {
    await storage.init();
    students = await storage.loadStudents();
    lessons = await storage.loadLessons();
    notes = await storage.loadNotes();
    ready = true;
    notifyListeners();
  }

  // ------- STUDENTI -------
  Future<void> addStudent(String name, Color color) async {
    students.add(Student(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      color: color,
    ));
    await storage.saveAll(students: students, lessons: lessons, notes: notes);
    notifyListeners();
  }
Future<void> addLesson(Lesson l) async {
  print("📌 addLesson chiamato per ${l.title} alle ${l.start}");

  lessons.add(l);
  await storage.saveAll(students: students, lessons: lessons, notes: notes);

  print("📌 Ora programmo notifica...");
  await NotificationService.scheduleLessonNotification(
    id: l.id,
    title: l.title,
    start: l.start,
  );

  notifyListeners();
}


  Future<void> updateLesson(Lesson l) async {
    final i = lessons.indexWhere((e) => e.id == l.id);
    if (i != -1) {
      lessons[i] = l;
      await storage.saveAll(students: students, lessons: lessons, notes: notes);

      // 🔔 Aggiorna notifica
      await NotificationService.cancelLessonNotification(l.id);
      await NotificationService.scheduleLessonNotification(
        id: l.id,
        title: l.title,
        start: l.start,
      );

      print('✏️ Lezione aggiornata: ${l.title} (${l.start})');
      notifyListeners();
    }
  }

  Future<void> deleteLesson(String id) async {
    lessons.removeWhere((e) => e.id == id);
    await storage.saveAll(students: students, lessons: lessons, notes: notes);

    // 🔔 Cancella notifica se esiste
    await NotificationService.cancelLessonNotification(id);

    print('❌ Lezione eliminata: $id');
    notifyListeners();
  }

  // ------- NOTE -------
  Future<void> addNote(Note n) async {
    notes.add(n);
    await storage.saveAll(students: students, lessons: lessons, notes: notes);
    notifyListeners();
  }

  Future<void> updateNote(Note n) async {
    final i = notes.indexWhere((e) => e.id == n.id);
    if (i != -1) {
      notes[i] = n;
      await storage.saveAll(students: students, lessons: lessons, notes: notes);
      notifyListeners();
    }
  }

  Future<void> deleteNote(String id) async {
    notes.removeWhere((e) => e.id == id);
    await storage.saveAll(students: students, lessons: lessons, notes: notes);
    notifyListeners();
  }
}
