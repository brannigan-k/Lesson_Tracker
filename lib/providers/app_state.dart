import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/school.dart';
import '../models/lesson.dart';
import '../services/sheets_service.dart';

class AppState extends ChangeNotifier {
  final List<School> _schools = [];
  final List<Lesson> _lessons = [];

  String _instructorName = '';
  String get instructorName => _instructorName;

  List<School> get schools => List.unmodifiable(_schools);

  List<Lesson> lessonsFor(String schoolId) =>
      _lessons.where((l) => l.schoolId == schoolId).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

  // ---- CRUD Schools ----
  void addSchool(School s) {
    _schools.add(s);
    saveToDisk();
    SheetsService.instance.createSchool(s);
    notifyListeners();
  }

  void updateSchool(School s) {
    final i = _schools.indexWhere((x) => x.id == s.id);
    if (i != -1) _schools[i] = s;
    saveToDisk();
    notifyListeners();
  }

  void deleteSchool(String id) {
    _schools.removeWhere((s) => s.id == id);
    _lessons.removeWhere((l) => l.schoolId == id);
    saveToDisk();
    SheetsService.instance.deleteSchool(id);
    notifyListeners();
  }

  // ---- CRUD Lessons ----
  void addLesson(Lesson l) {
    _lessons.add(l);
    saveToDisk();
    SheetsService.instance.createLesson(l);
    notifyListeners();
  }

  void updateLesson(Lesson l) {
    final i = _lessons.indexWhere((x) => x.id == l.id);
    if (i != -1) _lessons[i] = l;
    saveToDisk();
    SheetsService.instance.updateLesson(l);
    notifyListeners();
  }

  void deleteLesson(String id) {
    final idx = _lessons.indexWhere((x) => x.id == id);
    if (idx != -1) {
      final l = _lessons[idx];
      _lessons.removeAt(idx);
      saveToDisk();
      SheetsService.instance.deleteLesson(l);
      notifyListeners();
    }
  }

  // ---- Earnings ----
  double earningsForMonth(int year, int month) {
    double total = 0;
    for (final s in _schools) {
      final hours = _lessons
          .where((l) =>
      l.schoolId == s.id && l.date.year == year && l.date.month == month)
          .fold<double>(0, (a, b) => a + b.hours);
      total += hours * s.hourlyRate;
    }
    return double.parse(total.toStringAsFixed(2));
  }

  double earningsAllTime() {
    double total = 0;
    for (final s in _schools) {
      final hours = _lessons
          .where((l) => l.schoolId == s.id)
          .fold<double>(0, (a, b) => a + b.hours);
      total += hours * s.hourlyRate;
    }
    return double.parse(total.toStringAsFixed(2));
  }

  // ---- Instructor Name ----
  void setInstructorName(String name) {
    _instructorName = name.trim();
    saveToDisk();
    notifyListeners();
  }

  // ---- Persistence ----
  Future<void> loadFromDisk() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final s = prefs.getString('schools');
      if (s != null) {
        final raw = (jsonDecode(s) as List).cast<dynamic>();
        _schools
          ..clear()
          ..addAll(raw.map((e) => School.fromJson(Map<String, dynamic>.from(e))));
      }
    } catch (_) {
      _schools.clear();
    }

    try {
      final l = prefs.getString('lessons');
      if (l != null) {
        final raw = (jsonDecode(l) as List).cast<dynamic>();
        _lessons
          ..clear()
          ..addAll(raw.map((e) => Lesson.fromJson(Map<String, dynamic>.from(e))));
      }
    } catch (_) {
      _lessons.clear();
    }

    _instructorName = prefs.getString('instructorName') ?? '';
    notifyListeners();
  }

  Future<void> saveToDisk() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'schools',
      jsonEncode(_schools.map((e) => e.toJson()).toList()),
    );
    await prefs.setString(
      'lessons',
      jsonEncode(_lessons.map((e) => e.toJson()).toList()),
    );
    await prefs.setString('instructorName', _instructorName);
  }


}


