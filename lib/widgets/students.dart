import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/student.dart';
import '../providers/students_provider.dart';
import 'student_item.dart';
import 'new_student.dart';

class StudentsScreen extends ConsumerStatefulWidget {
  const StudentsScreen({super.key});

  @override
  ConsumerState<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends ConsumerState<StudentsScreen> {
  var _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await ref.read(studentsProvider.notifier).loadStudents();
    } catch (err) {
      setState(() {
        _error = 'Failed to load data. Check your connection.';
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _showError(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Erorr'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('ОК'),
          ),
        ],
      ),
    );
  }

  void _openAddStudentOverlay() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color.fromARGB(255, 18, 18, 18),
      builder: (ctx) => NewStudent(
        onSave: (student) async {
          setState(() => _isLoading = true);
          try {
            await ref.read(studentsProvider.notifier).addStudent(student);
          } catch (e) {
            _showError('It was not possible to add the student.');
          }
          setState(() => _isLoading = false);
        },
      ),
    );
  }

  void _openEditStudentOverlay(Student student) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color.fromARGB(255, 18, 18, 18),
      builder: (ctx) => NewStudent(
        studentToEdit: student,
        onSave: (updatedStudent) async {
          setState(() => _isLoading = true);
          try {
            await ref
                .read(studentsProvider.notifier)
                .editStudent(updatedStudent);
          } catch (e) {
            _showError('It was not possible to update the student details.');
          }
          setState(() => _isLoading = false);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentsList = ref.watch(studentsProvider);

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(_error!, style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadData,
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    }

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddStudentOverlay,
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: const Icon(Icons.add, color: Colors.grey),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      body: studentsList.isEmpty
          ? const Center(
              child: Text(
                'No students found',
                style: TextStyle(color: Colors.white),
              ),
            )
          : ListView.builder(
              itemCount: studentsList.length,
              itemBuilder: (ctx, index) {
                final student = studentsList[index];

                return Dismissible(
                  key: ValueKey(student.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red.shade900,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: const Icon(
                      Icons.delete,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  onDismissed: (direction) {
                    final notifier = ref.read(studentsProvider.notifier);

                    notifier.removeStudentLocal(student);

                    ScaffoldMessenger.of(context).clearSnackBars();

                    ScaffoldMessenger.of(context)
                        .showSnackBar(
                          SnackBar(
                            content: Text('${student.firstName} delete'),
                            backgroundColor: Colors.grey.shade900,
                            duration: const Duration(seconds: 4),
                            action: SnackBarAction(
                              label: 'UNDO',
                              textColor: Colors.tealAccent,
                              onPressed: () {
                                notifier.insertStudentLocal(index, student);
                              },
                            ),
                          ),
                        )
                        .closed
                        .then((reason) {
                          if (reason != SnackBarClosedReason.action) {
                            notifier.removeStudentFromDb(student).catchError((
                              _,
                            ) {
                              notifier.insertStudentLocal(index, student);
                              _showError('Failed to delete from server.');
                            });
                          }
                        });
                  },
                  child: InkWell(
                    onTap: () => _openEditStudentOverlay(student),
                    child: StudentItem(student: student),
                  ),
                );
              },
            ),
    );
  }
}
