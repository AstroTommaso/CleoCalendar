import 'package:flutter/material.dart';

enum LessonSource { tutornow, private }

class Student {
  final String id;
  String name;
  Color color;

  Student({required this.id, required this.name, required this.color});

factory Student.fromJson(Map<String, dynamic> j) => Student(
      id: j['id'],
      name: j['name'],
      color: j['colorValue'] == null
          ? Colors.teal // colore di fallback
          : Color(j['colorValue'] as int),
    );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'colorValue': color.value,
      };
}

class Lesson {
  final String id;
  String title;
  DateTime start;
  DateTime end;
  LessonSource source;
  String? studentId;
  String? meetLink;

  Lesson({
    required this.id,
    required this.title,
    required this.start,
    required this.end,
    required this.source,
    this.studentId,
    this.meetLink,
  });

  factory Lesson.fromJson(Map<String, dynamic> j) => Lesson(
        id: j['id'],
        title: j['title'],
        start: DateTime.parse(j['start']),
        end: DateTime.parse(j['end']),
        source: LessonSource.values.firstWhere((e) => e.toString() == j['source']),
        studentId: j['studentId'],
        meetLink: j['meetLink'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'start': start.toIso8601String(),
        'end': end.toIso8601String(),
        'source': source.toString(),
        'studentId': studentId,
        'meetLink': meetLink,
      };
}

class Note {
  final String id;
  String title;
  String content;

  Note({required this.id, required this.title, required this.content});

  factory Note.fromJson(Map<String, dynamic> j) => Note(
        id: j['id'],
        title: j['title'],
        content: j['content'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
      };
}
