import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import '../models/student.dart';

class StudentsNotifier extends StateNotifier<List<Student>> {
  StudentsNotifier() : super([]);

  static const _baseUrl =
      'https://student-58185-default-rtdb.europe-west1.firebasedatabase.app/students.jsn';

  Future<void> loadStudents() async {
    try {
      final response = await http.get(Uri.parse(_baseUrl));

      if (response.statusCode >= 400) {
        throw Exception('Failed to fetch data');
      }

      if (response.body == 'null') {
        state = [];
        return;
      }

      final Map<String, dynamic> listData = json.decode(response.body);
      final List<Student> loadedStudents = [];

      listData.forEach((id, data) {
        final department = Department.values.firstWhere(
          (e) => e.toString() == data['department'],
          orElse: () => Department.it,
        );

        final gender = Gender.values.firstWhere(
          (e) => e.toString() == data['gender'],
          orElse: () => Gender.male,
        );

        loadedStudents.add(
          Student(
            id: id,
            firstName: data['firstName'],
            lastName: data['lastName'],
            department: department,
            grade: data['grade'],
            gender: gender,
          ),
        );
      });

      state = loadedStudents;
    } catch (error) {
      throw Exception('Could not load students');
    }
  }

  Future<void> addStudent(Student student) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        body: json.encode({
          'firstName': student.firstName,
          'lastName': student.lastName,
          'grade': student.grade,
          'department': student.department.toString(),
          'gender': student.gender.toString(),
        }),
      );

      final newId = json.decode(response.body)['name'];
      state = [...state, student.copyWith(id: newId)];
    } catch (error) {
      throw Exception('Could not add student');
    }
  }

  Future<void> editStudent(Student student) async {
    final url = Uri.parse(
      _baseUrl.replaceFirst('.json', '/${student.id}.json'),
    );

    try {
      await http.patch(
        url,
        body: json.encode({
          'firstName': student.firstName,
          'lastName': student.lastName,
          'grade': student.grade,
          'department': student.department.toString(),
          'gender': student.gender.toString(),
        }),
      );

      state = [
        for (final s in state)
          if (s.id == student.id) student else s,
      ];
    } catch (error) {
      throw Exception('Could not update student');
    }
  }

  void removeStudentLocal(Student student) {
    state = state.where((m) => m.id != student.id).toList();
  }

  void insertStudentLocal(int index, Student student) {
    final newState = [...state];
    newState.insert(index, student);
    state = newState;
  }

  Future<void> removeStudentFromDb(Student student) async {
    final url = Uri.parse(
      _baseUrl.replaceFirst('.json', '/${student.id}.json'),
    );

    try {
      final response = await http.delete(url);
      if (response.statusCode >= 400) {
        state = [...state, student];
        throw Exception('Could not delete student');
      }
    } catch (error) {
      state = [...state, student];
      rethrow;
    }
  }
}

final studentsProvider = StateNotifierProvider<StudentsNotifier, List<Student>>(
  (ref) {
    return StudentsNotifier();
  },
);
