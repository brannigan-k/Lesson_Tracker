// lib/models/lesson.dart
import 'dart:convert';

class Lesson {
  String id;
  String schoolId;
  DateTime date;     // calendar date only
  String timeIn;     // "HHmm" e.g. "1500"
  String timeOut;    // "HHmm" e.g. "1730"
  String description;
  double hours;

  Lesson({
    required this.id,
    required this.schoolId,
    required this.date,
    required this.timeIn,
    required this.timeOut,
    required this.description,
    required this.hours,
  });

  /// Tolerant JSON factory: supports old/variant keys and formats.
  factory Lesson.fromJson(Map<String, dynamic> json) {
    // date can be ISO string or millis since epoch
    DateTime parseDate(dynamic v) {
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
      if (v is String) {
        // try ISO first
        try { return DateTime.parse(v); } catch (_) {}
        // fallback: "d/M/yy"
        final parts = v.split('/');
        if (parts.length == 3) {
          final d = int.tryParse(parts[0]) ?? 1;
          final m = int.tryParse(parts[1]) ?? 1;
          final y = int.tryParse(parts[2]) ?? DateTime.now().year;
          // normalize 2-digit years
          final year = (y < 100) ? 2000 + y : y;
          return DateTime(year, m, d);
        }
      }
      return DateTime.now();
    }

    String _pickStr(Map<String, dynamic> j, List<String> keys, {String def = ''}) {
      for (final k in keys) {
        final v = j[k];
        if (v is String && v.isNotEmpty) return v;
        if (v is num) return v.toString();
      }
      return def;
    }

    double _pickNum(Map<String, dynamic> j, List<String> keys, {double def = 0}) {
      for (final k in keys) {
        final v = j[k];
        if (v is num) return v.toDouble();
        if (v is String) {
          final n = double.tryParse(v);
          if (n != null) return n;
        }
      }
      return def;
    }

    return Lesson(
      id: _pickStr(json, const ['id']),
      schoolId: _pickStr(json, const ['schoolId', 'schoolid']),
      date: parseDate(json['date']),
      timeIn: _pickStr(json, const ['timeIn', 'timein']),
      timeOut: _pickStr(json, const ['timeOut', 'timeout']),
      description: _pickStr(json, const ['description']),
      hours: _pickNum(json, const ['hours', 'hrs']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'schoolId': schoolId,
    'date': date.toIso8601String(),
    'timeIn': timeIn,
    'timeOut': timeOut,
    'description': description,
    'hours': hours,
  };

  /// Convenience for local persistence (SharedPreferences)
  static List<Map<String, dynamic>> encodeList(List<Lesson> items) =>
      items.map((e) => e.toJson()).toList();

  static List<Lesson> decodeList(String jsonStr) =>
      (jsonDecode(jsonStr) as List)
          .cast<Map<String, dynamic>>()
          .map(Lesson.fromJson)
          .toList();

  Lesson copyWith({
    String? id,
    String? schoolId,
    DateTime? date,
    String? timeIn,
    String? timeOut,
    String? description,
    double? hours,
  }) {
    return Lesson(
      id: id ?? this.id,
      schoolId: schoolId ?? this.schoolId,
      date: date ?? this.date,
      timeIn: timeIn ?? this.timeIn,
      timeOut: timeOut ?? this.timeOut,
      description: description ?? this.description,
      hours: hours ?? this.hours,
    );
  }
}
