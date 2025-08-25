import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/school.dart';
import '../models/lesson.dart';

class SheetsService {
  SheetsService._();
  static final instance = SheetsService._();

  static const String _endpoint = 'https://script.google.com/macros/s/AKfycbyPgjbni5jl8fq99gx98RjfKTNBptWc5MHIhxRrAE6EqHfNT5EWkC-SjMcnQkX3fK9o1Q/exec'; // <-- replace

  Future<void> createSchool(School s) => _post({
    'action': 'createSchool',
    'payload': s.toJson(),
  });

  Future<void> deleteSchool(String schoolId) => _post({
    'action': 'deleteSchool',
    'payload': {'id': schoolId},
  });

  Future<void> createLesson(Lesson l) => _post({
    'action': 'createLesson',
    'payload': {
      ...l.toJson(),
      'hours': l.hours,
    },
  });

  Future<void> updateLesson(Lesson l) => _post({
    'action': 'updateLesson',
    'payload': {
      ...l.toJson(),
      'hours': l.hours,
    },
  });

  Future<void> deleteLesson(Lesson l) => _post({
    'action': 'deleteLesson',
    'payload': {'id': l.id, 'schoolId': l.schoolId},
  });

  Future<void> _post(Map<String, dynamic> body) async {
    if (_endpoint.startsWith('YOUR_')) return; // no-op until configured
    try {
      await http.post(Uri.parse(_endpoint),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(body));
    } catch (_) {/* ignore for now */}
  }
}
