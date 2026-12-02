import 'package:aut_cse464_class_project/models/student_model.dart';
import 'package:flutter/material.dart';

class StudentCard extends StatelessWidget {
  final StudentModel student;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const StudentCard({
    super.key,
    required this.student,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final initial = student.name.trim().isEmpty
        ? '?'
        : student.name.trim().substring(0, 1).toUpperCase();

    return Card(
      elevation: 6,
      child: ListTile(
        onTap: onTap,
        title: Text(student.name),
        subtitle: Text(
          '${student.department} • ${student.id} • CGPA ${student.cgpa}',
        ),
        leading: CircleAvatar(
          backgroundColor: Colors.pink,
          child: Text(
            initial,
            style: const TextStyle(fontSize: 20, color: Colors.white),
          ),
        ),
        trailing: onDelete == null
            ? null
            : IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                tooltip: 'Delete',
                onPressed: onDelete,
              ),
      ),
    );
  }
}
