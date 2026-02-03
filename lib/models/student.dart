import 'package:flutter/material.dart';

enum Department { finance, law, it, medical }

enum Gender { male, female }

const Map<Department, IconData> departmentIcons = {
  Department.finance: Icons.account_balance,
  Department.law: Icons.gavel,
  Department.it: Icons.computer,
  Department.medical: Icons.medical_services,
};

const Map<Department, String> departmentNames = {
  Department.finance: 'Finance & Credit',
  Department.law: 'Law & Justice',
  Department.it: 'IT & Engineering',
  Department.medical: 'Medical Science',
};

const Map<Department, Color> departmentColors = {
  Department.finance: Color(0xFF4CAF50),
  Department.law: Color(0xFFF44336),
  Department.it: Color(0xFF2196F3),
  Department.medical: Color(0xFF9C27B0),
};

class Student {
  final String id;
  final String firstName;
  final String lastName;
  final Department department;
  final int grade;
  final Gender gender;

  Student({
    String? id,
    required this.firstName,
    required this.lastName,
    required this.department,
    required this.grade,
    required this.gender,
  }) : id = id ?? DateTime.now().toString();

  Student copyWith({
    String? id,
    String? firstName,
    String? lastName,
    Department? department,
    int? grade,
    Gender? gender,
  }) {
    return Student(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      department: department ?? this.department,
      grade: grade ?? this.grade,
      gender: gender ?? this.gender,
    );
  }
}
