import 'package:flutter/material.dart';

import '../data/attendance_store.dart';
import '../models/attendance_models.dart';
import '../widgets/attendance_widgets.dart';

class AddClassScreen extends StatefulWidget {
  const AddClassScreen({super.key, required this.store});

  final AttendanceStore store;

  @override
  State<AddClassScreen> createState() => _AddClassScreenState();
}

class _AddClassScreenState extends State<AddClassScreen> {
  static const _disciplines = {
    'CS': 'Computer Science',
    'AI': 'Artificial Intelligence',
    'SE': 'Software Engineering',
  };

  AttendanceStore get _store => widget.store;
  final _form = GlobalKey<FormState>();
  late var _data = _load();
  int? _courseId;
  String _discipline = 'CS';
  int? _semester;
  String? _section;
  bool _saving = false;

  Future<(List<Course>, List<ClassGroup>)> _load() =>
      (_store.courses(), _store.classes()).wait;

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await _store.addClass(
        courseId: _courseId!,
        discipline: _discipline,
        semester: _semester!,
        section: _section!,
      );
      if (!mounted) return;
      setState(() {
        _courseId = null;
        _discipline = 'CS';
        _semester = null;
        _section = null;
        _data = _load();
      });
      showAttendanceMessage(context, 'Class saved.');
    } catch (error) {
      if (!mounted) return;
      showAttendanceMessage(
        context,
        attendanceSaveError(error, duplicate: 'This class already exists.'),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: AttendancePage(
        title: 'Add Class',
        children: [
          AttendanceData(
            future: _data,
            onRetry: () => setState(() => _data = _load()),
            builder: (data) {
              final (courses, classes) = data;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AttendanceCard(
                    child: Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AttendanceSelect<int>(
                            label: 'Subject (course)',
                            icon: Icons.menu_book_outlined,
                            options: {
                              for (final course in courses)
                                course.id: course.label,
                            },
                            value: _courseId,
                            onChanged: _saving ? null : (id) => _courseId = id,
                          ),
                          const SizedBox(height: 16),
                          AttendanceSelect<String>(
                            label: 'Discipline',
                            icon: Icons.school_outlined,
                            options: _disciplines,
                            value: _discipline,
                            onChanged: _saving
                                ? null
                                : (value) => _discipline = value!,
                          ),
                          const SizedBox(height: 16),
                          AttendanceSelect<int>(
                            label: 'Semester',
                            icon: Icons.layers_outlined,
                            options: {for (var i = 1; i <= 8; i++) i: '$i'},
                            value: _semester,
                            onChanged: _saving
                                ? null
                                : (value) => _semester = value,
                          ),
                          const SizedBox(height: 16),
                          AttendanceSelect<String>(
                            label: 'Section',
                            icon: Icons.group_outlined,
                            options: const {
                              'A': 'A',
                              'B': 'B',
                              'C': 'C',
                              'D': 'D',
                              'E': 'E',
                            },
                            value: _section,
                            onChanged: _saving
                                ? null
                                : (value) => _section = value,
                          ),
                          const SizedBox(height: 16),
                          AttendanceButton(
                            label: _saving ? 'Saving…' : 'Save Class',
                            icon: Icons.save_outlined,
                            onPressed: _saving ? null : _save,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const AttendanceSection(title: 'Saved Classes'),
                  if (classes.isEmpty)
                    const AttendanceCard(child: Text('No classes added yet.')),
                  for (final group in classes)
                    AttendanceCard(
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.groups_outlined),
                        title: Text(group.course.label),
                        subtitle: Text(group.label),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
