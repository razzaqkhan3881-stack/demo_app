import 'package:flutter/material.dart';

import '../data/attendance_store.dart';
import '../widgets/attendance_widgets.dart';
import 'attendance_dashboard_screen.dart';

class AttendanceLoginScreen extends StatefulWidget {
  const AttendanceLoginScreen({super.key, required this.store});

  final AttendanceStore store;

  @override
  State<AttendanceLoginScreen> createState() => _AttendanceLoginScreenState();
}

class _AttendanceLoginScreenState extends State<AttendanceLoginScreen> {
  final _form = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _login() {
    if (!_form.currentState!.validate()) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => AttendanceDashboardScreen(store: widget.store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.bottomCenter,
            child: FractionallySizedBox(
              widthFactor: 1,
              heightFactor: 0.5,
              child: Image.asset(
                'assets/images/AttendanceApploginbackgroundimg.jpg',
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset(
                        'assets/logoimage.png',
                        height: 116,
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Attendance Management',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 20),
                      AttendanceCard(
                        child: Form(
                          key: _form,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AttendanceTextField(
                                label: 'Email or Registration No.',
                                icon: Icons.email_outlined,
                                controller: _username,
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? 'Enter username'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              AttendanceTextField(
                                label: 'Password',
                                icon: Icons.lock_outline,
                                controller: _password,
                                obscureText: _hidePassword,
                                trailing: IconButton(
                                  tooltip: _hidePassword
                                      ? 'Show password'
                                      : 'Hide password',
                                  onPressed: () => setState(
                                    () => _hidePassword = !_hidePassword,
                                  ),
                                  icon: Icon(
                                    _hidePassword
                                        ? Icons.visibility_off
                                        : Icons.visibility,
                                  ),
                                ),
                                validator: (value) =>
                                    value == null || value.isEmpty
                                    ? 'Enter password'
                                    : null,
                              ),
                              const SizedBox(height: 20),
                              AttendanceButton(
                                label: 'Login',
                                icon: Icons.arrow_forward,
                                onPressed: _login,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
