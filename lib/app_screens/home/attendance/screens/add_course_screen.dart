import 'package:flutter/material.dart';

import '../data/attendance_store.dart';
import '../models/attendance_models.dart';
import '../widgets/attendance_widgets.dart';

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key, required this.store});

  final AttendanceStore store;

  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  AttendanceStore get _store => widget.store;
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _code = TextEditingController();
  late Future<List<Course>> _courses = _store.courses();
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      await _store.addCourse(
        title: _title.text.trim(),
        code: _code.text.trim().toUpperCase(),
      );
      if (!mounted) return;
      _title.clear();
      _code.clear();
      setState(() => _courses = _store.courses());
      showAttendanceMessage(context, 'Course saved.');
    } catch (error) {
      if (!mounted) return;
      showAttendanceMessage(
        context,
        attendanceSaveError(
          error,
          duplicate: 'This course code already exists.',
        ),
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
        title: 'Add Course',
        children: [
          AttendanceCard(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AttendanceTextField(
                    label: 'Course title',
                    icon: Icons.menu_book_outlined,
                    controller: _title,
                    enabled: !_saving,
                    capitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 16),
                  AttendanceTextField(
                    label: 'Course code',
                    icon: Icons.tag,
                    controller: _code,
                    enabled: !_saving,
                    capitalization: TextCapitalization.characters,
                  ),
                  const SizedBox(height: 16),
                  AttendanceButton(
                    label: _saving ? 'Saving…' : 'Save Course',
                    icon: Icons.save_outlined,
                    onPressed: _saving ? null : _save,
                  ),
                ],
              ),
            ),
          ),
          const AttendanceSection(title: 'Available Courses'),
          AttendanceData(
            future: _courses,
            onRetry: () => setState(() => _courses = _store.courses()),
            builder: (courses) => AttendanceCard(
              child: Column(
                children: [
                  for (final course in courses)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.menu_book_outlined),
                      title: Text(course.title),
                      subtitle: course.code == null ? null : Text(course.code!),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
