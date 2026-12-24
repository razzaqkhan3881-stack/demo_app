import 'package:flutter/material.dart';

import '../data/attendance_store.dart';
import '../models/attendance_models.dart';
import '../widgets/attendance_widgets.dart';
import 'add_class_screen.dart';
import 'add_course_screen.dart';
import 'mark_attendance_screen.dart';
import 'schedule_screen.dart';

class AttendanceDashboardScreen extends StatefulWidget {
  const AttendanceDashboardScreen({super.key, required this.store});

  final AttendanceStore store;

  @override
  State<AttendanceDashboardScreen> createState() =>
      _AttendanceDashboardScreenState();
}

class _AttendanceDashboardScreenState extends State<AttendanceDashboardScreen> {
  AttendanceStore get _store => widget.store;
  DateTime _today = DateTime.now();
  late var _data = _load();

  Future<(List<ClassGroup>, List<ClassSchedule>)> _load() =>
      (_store.classes(), _store.schedules(weekday: _today.weekday)).wait;

  void _refresh() => setState(() {
    _today = DateTime.now();
    _data = _load();
  });

  Future<void> _open(Widget screen) async {
    await Navigator.of(context)
        .push<void>(MaterialPageRoute(builder: (context) => screen));
    if (mounted) _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return AttendancePage(
      title: 'Attendance Dashboard',
      children: [
        AttendanceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AttendanceSection(title: 'Welcome Back!'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  AttendanceButton(
                    label: 'Add Course',
                    icon: Icons.menu_book_outlined,
                    onPressed: () => _open(AddCourseScreen(store: _store)),
                  ),
                  AttendanceButton(
                    label: 'Add Class',
                    icon: Icons.groups_outlined,
                    onPressed: () => _open(AddClassScreen(store: _store)),
                  ),
                  AttendanceButton(
                    label: 'Add Schedule',
                    icon: Icons.calendar_month_outlined,
                    onPressed: () => _open(ScheduleScreen(store: _store)),
                  ),
                ],
              ),
            ],
          ),
        ),
        AttendanceData(
          future: _data,
          onRetry: _refresh,
          builder: (data) {
            final (classes, schedules) = data;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AttendanceSection(
                  title: "Today's Classes",
                  trailing: MaterialLocalizations.of(context)
                      .formatMediumDate(_today),
                ),
                if (schedules.isEmpty)
                  const AttendanceCard(
                    child: Text('No classes scheduled today.'),
                  ),
                for (final schedule in schedules)
                  _ClassCard(
                    group: schedule.group,
                    time: schedule.timeLabel,
                    onAttendance: () => _open(
                      MarkAttendanceScreen(
                        group: schedule.group,
                        store: _store,
                      ),
                    ),
                  ),
                const AttendanceSection(title: 'Saved Classes'),
                if (classes.isEmpty)
                  const AttendanceCard(
                    child: Text('Add a class to start taking attendance.'),
                  ),
                for (final group in classes)
                  _ClassCard(
                    group: group,
                    onAttendance: () => _open(
                      MarkAttendanceScreen(group: group, store: _store),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({
    required this.group,
    required this.onAttendance,
    this.time,
  });

  final ClassGroup group;
  final VoidCallback onAttendance;
  final String? time;

  @override
  Widget build(BuildContext context) {
    return AttendanceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.course.label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(group.label),
          if (time case final slot?) Text(slot),
          const SizedBox(height: 8),
          AttendanceButton(
            label: 'Mark Attendance',
            icon: Icons.fact_check_outlined,
            onPressed: onAttendance,
          ),
        ],
      ),
    );
  }
}
