import 'package:flutter/material.dart';
import '../models/student.dart';

class NewStudent extends StatefulWidget {
  final Function(Student) onSave;
  final Student? studentToEdit;

  const NewStudent({super.key, required this.onSave, this.studentToEdit});

  @override
  State<NewStudent> createState() => _NewStudentState();
}

class _NewStudentState extends State<NewStudent> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _gradeController = TextEditingController();

  Department _selectedDepartment = Department.it;
  Gender _selectedGender = Gender.male;

  @override
  void initState() {
    super.initState();
    if (widget.studentToEdit != null) {
      final student = widget.studentToEdit!;
      _firstNameController.text = student.firstName;
      _lastNameController.text = student.lastName;
      _gradeController.text = student.grade.toString();
      _selectedDepartment = student.department;
      _selectedGender = student.gender;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _gradeController.dispose();
    super.dispose();
  }

  void _submitData() {
    if (_firstNameController.text.trim().isEmpty ||
        _lastNameController.text.trim().isEmpty ||
        _gradeController.text.trim().isEmpty) {
      return;
    }

    final enteredGrade = int.tryParse(_gradeController.text);
    if (enteredGrade == null) return;

    final id = widget.studentToEdit?.id;

    widget.onSave(
      Student(
        id: id,
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        department: _selectedDepartment,
        grade: enteredGrade,
        gender: _selectedGender,
      ),
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _firstNameController,
            maxLength: 50,
            decoration: const InputDecoration(
              labelText: 'First Name',
              counterText: '',
            ),
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  maxLength,
                }) {
                  return Text(
                    '$currentLength/$maxLength',
                    style: const TextStyle(color: Colors.grey),
                  );
                },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _lastNameController,
            maxLength: 50,
            decoration: const InputDecoration(labelText: 'Last Name'),
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  maxLength,
                }) {
                  return Text(
                    '$currentLength/$maxLength',
                    style: const TextStyle(color: Colors.grey),
                  );
                },
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _gradeController,
            decoration: const InputDecoration(labelText: 'Grade'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 20),
          DropdownButtonHideUnderline(
            child: DropdownButton<Gender>(
              value: _selectedGender,
              icon: const Icon(Icons.arrow_drop_down, color: Colors.teal),
              isDense: true,
              dropdownColor: const Color.fromARGB(255, 30, 30, 30),
              items: Gender.values.map((g) {
                return DropdownMenuItem(
                  value: g,
                  child: Text(
                    g.name.toUpperCase(),
                    style: TextStyle(
                      color: Colors.teal.shade200,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  _selectedGender = value;
                });
              },
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Department>(
                    value: _selectedDepartment,
                    isExpanded: true,
                    dropdownColor: const Color.fromARGB(255, 30, 30, 30),
                    items: Department.values.map((dept) {
                      return DropdownMenuItem(
                        value: dept,
                        child: Row(
                          children: [
                            Icon(
                              departmentIcons[dept],
                              size: 20,
                              color: Colors.teal,
                            ),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                                departmentNames[dept]!,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.teal),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedDepartment = value;
                      });
                    },
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: _submitData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 40, 40, 40),
                  foregroundColor: Colors.grey,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                child: const Text('Save Student'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
