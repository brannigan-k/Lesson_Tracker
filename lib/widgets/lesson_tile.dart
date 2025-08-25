import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/lesson.dart';

class LessonTile extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const LessonTile({
    super.key,
    required this.lesson,
    required this.onEdit,
    required this.onDelete,
  });

  String _fmtDate(DateTime d) => DateFormat('d/M/yy').format(d);

  String _fmtHHmm(String v) {
    if (v.length == 4 && int.tryParse(v) != null) return v; // "1500"
    final parsed = DateTime.tryParse(v);
    if (parsed != null) return DateFormat('HHmm').format(parsed);
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '0000';
    return (digits + '0000').substring(0, 4);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(
          lesson.description.isEmpty ? 'Lesson' : lesson.description,
        ),
        subtitle: Text(
          '${_fmtDate(lesson.date)} • '
              '${_fmtHHmm(lesson.timeIn)} - ${_fmtHHmm(lesson.timeOut)} • '
              '${lesson.hours.toStringAsFixed(2)} hrs',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit') onEdit();
            if (v == 'delete') onDelete();
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
