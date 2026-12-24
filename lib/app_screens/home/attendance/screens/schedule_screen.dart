import 'package:flutter/material.dart';

import '../data/attendance_store.dart';
import '../models/attendance_models.dart';
import '../widgets/attendance_widgets.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key, required this.store});

  final AttendanceStore store;

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  AttendanceStore get _store => widget.store;
  final _form = GlobalKey<FormState>();
  late var _data = _load();
  int? _classId;
  int? _weekday;
  int? _timeSlot;
  int? _editingId;
  int _formRevision = 0;
  bool _saving = false;

  Future<(List<ClassGroup>, List<ClassSchedule>)> _load() =>
      (_store.classes(), _store.schedules()).wait;

  void _setForm(ClassSchedule? schedule) {
    _editingId = schedule?.id;
    _classId = schedule?.group.id;
    _weekday = schedule?.weekday;
    _timeSlot = schedule?.timeSlot;
    _formRevision++;
  }

  Future<void> _change(
    Future<void> Function() write, {
    required String message,
    required bool clearForm,
  }) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await write();
      if (!mounted) return;
      setState(() {
        if (clearForm) _setForm(null);
        _data = _load();
      });
      showAttendanceMessage(context, message);
    } catch (error) {
      if (!mounted) return;
      showAttendanceMessage(
        context,
        attendanceSaveError(
          error,
          duplicate: 'This class already has that day and time slot.',
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    _change(
      () => _store.saveSchedule(
        id: _editingId,
        classId: _classId!,
        weekday: _weekday!,
        timeSlot: _timeSlot!,
      ),
      message: _editingId == null ? 'Schedule saved.' : 'Schedule updated.',
      clearForm: true,
    );
  }

  void _edit(ClassSchedule schedule) {
    setState(() => _setForm(schedule));
    Scrollable.ensureVisible(
      _form.currentContext!,
      duration: const Duration(milliseconds: 250),
    );
  }

  Future<void> _confirmDelete(ClassSchedule schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete schedule?'),
        content: Text(
          '${schedule.group.course.title} · ${schedule.dayLabel}\n${schedule.timeLabel}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _change(
      () => _store.deleteSchedule(schedule.id),
      message: 'Schedule deleted.',
      clearForm: _editingId == schedule.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: AttendancePage(
        title: 'Add Class Schedule',
        children: [
          AttendanceData(
            future: _data,
            onRetry: () => setState(() => _data = _load()),
            builder: (data) {
              final (classes, schedules) = data;
              if (classes.isEmpty) {
                return const AttendanceCard(
                  child: Text('Add a class before creating a schedule.'),
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AttendanceCard(
                    child: Form(
                      key: _form,
                      child: Column(
                        key: ValueKey(_formRevision),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AttendanceSelect<int>(
                            label: 'Class',
                            icon: Icons.groups_outlined,
                            options: {
                              for (final group in classes)
                                group.id:
                                    '${group.discipline} ${group.semester}${group.section} · ${group.course.label}',
                            },
                            value: _classId,
                            onChanged: _saving
                                ? null
                                : (value) => _classId = value,
                          ),
                          const SizedBox(height: 16),
                          AttendanceSelect<int>(
                            label: 'Day',
                            icon: Icons.calendar_today_outlined,
                            options: {
                              for (final (index, day) in scheduleDays.indexed)
                                index + 1: day,
                            },
                            value: _weekday,
                            onChanged: _saving
                                ? null
                                : (value) => _weekday = value,
                          ),
                          const SizedBox(height: 16),
                          AttendanceSelect<int>(
                            label: 'Time slot',
                            icon: Icons.schedule,
                            options: {
                              for (final (index, time)
                                  in scheduleTimeSlots.indexed)
                                index: time,
                            },
                            value: _timeSlot,
                            onChanged: _saving
                                ? null
                                : (value) => _timeSlot = value,
                          ),
                          const SizedBox(height: 16),
                          Wrap(
                            alignment: WrapAlignment.end,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              TextButton(
                                onPressed: _saving
                                    ? null
                                    : () => setState(() => _setForm(null)),
                                child: const Text('Clear'),
                              ),
                              AttendanceButton(
                                label: _saving
                                    ? 'Saving…'
                                    : _editingId == null
                                    ? 'Add Schedule'
                                    : 'Update Schedule',
                                icon: Icons.save_outlined,
                                onPressed: _saving ? null : _save,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const AttendanceSection(title: 'Saved Schedule'),
                  if (schedules.isEmpty)
                    const AttendanceCard(
                      child: Text('No schedules added yet.'),
                    ),
                  for (final schedule in schedules)
                    AttendanceCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            schedule.group.course.label,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(schedule.group.label),
                          Text('${schedule.dayLabel} · ${schedule.timeLabel}'),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                tooltip: 'Edit schedule',
                                onPressed: _saving
                                    ? null
                                    : () => _edit(schedule),
                                icon: const Icon(Icons.edit_outlined),
                              ),
                              IconButton(
                                tooltip: 'Delete schedule',
                                onPressed: _saving
                                    ? null
                                    : () => _confirmDelete(schedule),
                                icon: const Icon(Icons.delete_outline),
                              ),
                            ],
                          ),
                        ],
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
