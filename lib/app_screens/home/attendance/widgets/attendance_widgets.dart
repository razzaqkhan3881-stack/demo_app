import 'dart:async';

import 'package:flutter/material.dart';

import '../data/attendance_store.dart';

const attendanceBlue = Color(0xFF0755AE);

class AttendancePage extends StatelessWidget {
  const AttendancePage({
    super.key,
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      appBar: AppBar(
        backgroundColor: attendanceBlue,
        foregroundColor: Colors.white,
        title: Text(title),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => ListView(
            padding: EdgeInsets.symmetric(
              vertical: 16,
              horizontal: constraints.maxWidth > 760
                  ? (constraints.maxWidth - 728) / 2
                  : 16,
            ),
            children: children,
          ),
        ),
      ),
    );
  }
}

class AttendanceCard extends StatelessWidget {
  const AttendanceCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.white,
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }
}

class AttendanceSection extends StatelessWidget {
  const AttendanceSection({super.key, required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Wrap(
        spacing: 12,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (trailing case final text?) Text(text),
        ],
      ),
    );
  }
}

InputDecoration _fieldDecoration(String label, IconData icon) =>
    InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: const OutlineInputBorder(),
    );

class AttendanceTextField extends StatelessWidget {
  const AttendanceTextField({
    super.key,
    required this.label,
    required this.icon,
    required this.controller,
    this.enabled = true,
    this.capitalization = TextCapitalization.none,
    this.obscureText = false,
    this.trailing,
    this.validator,
  });

  final String label;
  final IconData icon;
  final TextEditingController controller;
  final bool enabled;
  final TextCapitalization capitalization;
  final bool obscureText;
  final Widget? trailing;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      enabled: enabled,
      textCapitalization: capitalization,
      obscureText: obscureText,
      decoration: _fieldDecoration(label, icon).copyWith(suffixIcon: trailing),
      validator:
          validator ??
          (value) => value == null || value.trim().isEmpty ? 'Required' : null,
    );
  }
}

class AttendanceSelect<T> extends StatelessWidget {
  const AttendanceSelect({
    super.key,
    required this.label,
    required this.icon,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final Map<T, String> options;
  final T? value;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: _fieldDecoration(label, icon),
      items: options.entries
          .map(
            (item) => DropdownMenuItem(
              value: item.key,
              child: Text(item.value, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: onChanged,
      validator: (value) => value == null ? 'Required' : null,
    );
  }
}

class AttendanceButton extends StatelessWidget {
  const AttendanceButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      style: FilledButton.styleFrom(backgroundColor: attendanceBlue),
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}

class AttendanceData<T> extends StatelessWidget {
  const AttendanceData({
    super.key,
    required this.future,
    required this.onRetry,
    required this.builder,
  });

  final Future<T> future;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasError) {
          return AttendanceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_attendanceLoadError(snapshot.error)),
                TextButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          );
        }
        return builder(snapshot.requireData);
      },
    );
  }
}

void showAttendanceMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

String _attendanceLoadError(Object? error) {
  if (error is ParallelWaitError<Object?, (AsyncError?, AsyncError?)>) {
    final (first, second) = error.errors;
    error = (first ?? second)?.error;
  }
  return switch (error) {
    AttendanceRequestException(:final message) => message,
    _ => 'Could not load attendance data.',
  };
}

String attendanceSaveError(Object error, {required String duplicate}) {
  if (error is AttendanceConflict) {
    return duplicate;
  }
  if (error is AttendanceRequestException) return error.message;
  return 'Could not save changes. Try again.';
}
