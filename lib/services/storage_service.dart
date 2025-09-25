import 'dart:convert';
import 'dart:io' as io;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../models.dart';

class StorageService {
  io.Directory? _appDir;

  io.File? get _dataFile =>
      _appDir == null ? null : io.File('${_appDir!.path}/data.json');

  Future<void> init() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      if (!prefs.containsKey('data_json')) {
        await prefs.setString(
          'data_json',
          jsonEncode({'students': [], 'lessons': [], 'notes': []}),
        );
      }
      return;
    }

    _appDir = await getApplicationDocumentsDirectory();
    if (!await _dataFile!.exists()) {
      await _dataFile!.writeAsString(
          jsonEncode({'students': [], 'lessons': [], 'notes': []}));
    }
  }

  Future<Map<String, dynamic>> _readAll() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return jsonDecode(prefs.getString('data_json')!) as Map<String, dynamic>;
    }
    final s = await _dataFile!.readAsString();
    return jsonDecode(s) as Map<String, dynamic>;
  }

  Future<void> _writeAll(Map<String, dynamic> data) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('data_json', jsonEncode(data));
    } else {
      await _dataFile!.writeAsString(jsonEncode(data));
    }
  }

  Future<List<Student>> loadStudents() async {
    final d = await _readAll();
    return (d['students'] as List).map((e) => Student.fromJson(e)).toList();
  }

  Future<List<Lesson>> loadLessons() async {
    final d = await _readAll();
    return (d['lessons'] as List).map((e) => Lesson.fromJson(e)).toList();
  }

  Future<List<Note>> loadNotes() async {
    final d = await _readAll();
    return (d['notes'] as List? ?? []).map((e) => Note.fromJson(e)).toList();
  }

  Future<void> saveAll({
    required List<Student> students,
    required List<Lesson> lessons,
    required List<Note> notes,
  }) async {
    await _writeAll({
      'students': students.map((e) => e.toJson()).toList(),
      'lessons': lessons.map((e) => e.toJson()).toList(),
      'notes': notes.map((e) => e.toJson()).toList(),
    });
  }
}
