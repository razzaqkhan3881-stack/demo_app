import 'package:flutter/material.dart';

import '../data/attendance_store.dart';
import '../models/attendance_models.dart';
import '../widgets/attendance_widgets.dart';

class MarkAttendanceScreen extends StatefulWidget {
  const MarkAttendanceScreen({
    super.key,
    required this.group,
    required this.store,
  });

  final AttendanceStore store;

  final ClassGroup group;

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  AttendanceStore get _store => widget.store;
  DateTime _date = DateTime.now();
  late Future<List<AttendanceStudent>> _students = _load();
  bool _saving = false;

  Future<List<AttendanceStudent>> _load() =>
      _store.students(widget.group.id, _date);

  void _refresh() => setState(() => _students = _load());

  Future<void> _chooseDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100, 12, 31),
      helpText: 'Select Attendance Date',
    );
    if (!mounted || date == null) return;
    setState(() {
      _date = date;
      _students = _load();
    });
  }

  Future<void> _addStudent() async {
    final added = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _AddStudentDialog(
        onSave: (registration, name) => _store.addStudent(
          classId: widget.group.id,
          registrationNumber: registration,
          name: name,
          date: _date,
        ),
      ),
    );
    if (!mounted || added != true) return;
    _refresh();
    showAttendanceMessage(context, 'Student added.');
  }

  Future<void> _mark(AttendanceStudent student, bool present) async {
    if (_saving || student.isPresent == present) return;
    setState(() => _saving = true);
    try {
      await _store.markAttendance(student.id, _date, present);
      if (mounted) _refresh();
    } catch (error) {
      if (mounted) {
        showAttendanceMessage(
          context,
          error is AttendanceRequestException
              ? error.message
              : 'Could not save attendance. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final group = widget.group;
    return PopScope(
      canPop: !_saving,
      child: AttendancePage(
        title: 'Mark Attendance',
        children: [
          AttendanceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.course.label,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(group.label),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _saving ? null : _chooseDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    MaterialLocalizations.of(context).formatFullDate(_date),
                  ),
                ),
              ],
            ),
          ),
          AttendanceData(
            future: _students,
            onRetry: _refresh,
            builder: (students) {
              final present = students
                  .where((student) => student.isPresent == true)
                  .length;
              final absent = students
                  .where((student) => student.isPresent == false)
                  .length;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      Chip(label: Text('Present: $present')),
                      Chip(label: Text('Absent: $absent')),
                      Chip(
                        label: Text(
                          'Unmarked: ${students.length - present - absent}',
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Expanded(
                        child: AttendanceSection(title: 'Students'),
                      ),
                      AttendanceButton(
                        label: 'Add Student',
                        icon: Icons.person_add_outlined,
                        onPressed: _saving ? null : _addStudent,
                      ),
                    ],
                  ),
                  if (students.isEmpty)
                    const AttendanceCard(child: Text('No students added yet.')),
                  for (final student in students)
                    _StudentCard(
                      student: student,
                      onChanged: _saving
                          ? null
                          : (present) => _mark(student, present),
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

class _StudentCard extends StatelessWidget {
  const _StudentCard({required this.student, required this.onChanged});

  final AttendanceStudent student;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final (label, icon) = switch (student.isPresent) {
      true => ('Present', Icons.check_circle_outline),
      false => ('Absent', Icons.cancel_outlined),
      null => ('Unmarked', Icons.radio_button_unchecked),
    };
    return AttendanceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(student.name, style: Theme.of(context).textTheme.titleMedium),
          Text(student.registrationNumber),
          PopupMenuButton<bool>(
            enabled: onChanged != null,
            onSelected: onChanged,
            tooltip: 'Set attendance for ${student.name}',
            itemBuilder: (context) => const [
              PopupMenuItem(value: true, child: Text('Present')),
              PopupMenuItem(value: false, child: Text('Absent')),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Icon(icon),
                  Text(label),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddStudentDialog extends StatefulWidget {
  const _AddStudentDialog({required this.onSave});

  final Future<void> Function(String registration, String name) onSave;

  @override
  State<_AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<_AddStudentDialog> {
  final _form = GlobalKey<FormState>();
  final _registration = TextEditingController();
  final _name = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _registration.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(_registration.text.trim(), _name.text.trim());
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = attendanceSaveError(
          error,
          duplicate: 'This registration number already exists in this class.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        scrollable: true,
        title: const Text('Add Student'),
        content: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AttendanceTextField(
                label: 'Registration number',
                icon: Icons.badge_outlined,
                controller: _registration,
                enabled: !_saving,
                capitalization: TextCapitalization.characters,
              ),
              const SizedBox(height: 12),
              AttendanceTextField(
                label: 'Student name',
                icon: Icons.person_outline,
                controller: _name,
                enabled: !_saving,
                capitalization: TextCapitalization.words,
              ),
              if (_error case final error?)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          AttendanceButton(
            label: _saving ? 'Saving…' : 'Add Student',
            icon: Icons.person_add_outlined,
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
