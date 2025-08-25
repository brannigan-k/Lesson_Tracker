import 'package:flutter/material.dart';
import '../models/school.dart';

class SchoolTile extends StatelessWidget {
  final School school;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const SchoolTile({
    super.key,
    required this.school,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(school.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(
          school.activity.isEmpty
              ? 'Rate: \$${school.hourlyRate.toStringAsFixed(2)}/hr'
              : '${school.activity} • \$${school.hourlyRate.toStringAsFixed(2)}/hr',
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit') onEdit();
            if (v == 'delete') onDelete();
          },
          itemBuilder: (c) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'delete', child: Text('Delete')),
          ],
        ),
      ),
    );
  }
}
