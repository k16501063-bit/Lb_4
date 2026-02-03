import 'package:flutter/material.dart';
import '../models/student.dart';

class StudentItem extends StatelessWidget {
  final Student student;

  const StudentItem({Key? key, required this.student}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final color = student.gender == Gender.male ? Colors.blue : Colors.pink;

    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ListTile(
        title: Text('${student.firstName} ${student.lastName}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(departmentIcons[student.department]),
            const SizedBox(width: 10),
            Text('${student.grade}'),
          ],
        ),
      ),
    );
  }
}
