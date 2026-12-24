import 'package:demo_app/app_screens/home/assignment_1/assignment_1_screen.dart';
import 'package:demo_app/app_screens/home/assignment_2/assignment_2_screen.dart';
import 'package:demo_app/app_screens/home/billcalculatorscreen.dart';
import 'package:demo_app/app_screens/home/bmi_calculator.dart';
import 'package:demo_app/app_screens/home/cgpacalculator.dart';
import 'package:demo_app/app_screens/home/chessboard.dart';
import 'package:demo_app/app_screens/home/electricity_bill_cal.dart';
import 'package:demo_app/app_screens/home/expense.dart';
import 'package:demo_app/app_screens/home/librarybooks.dart';
import 'package:demo_app/app_screens/home/mcqslistviewbuilder.dart';
import 'package:demo_app/app_screens/home/mcqsquestionsscreen.dart';
import 'package:demo_app/app_screens/home/onlineapiscreen.dart';
import 'package:demo_app/app_screens/home/traficviolationscreen.dart';
import 'package:demo_app/app_screens/sirali_tasks/budget_calculate.dart';
import 'package:demo_app/app_screens/sirali_tasks/dotnet_api_tasks/api_login_screen.dart';
import 'package:demo_app/app_screens/sirali_tasks/dotnet_api_tasks/api_notepad_entry_screen.dart';
import 'package:demo_app/app_screens/sirali_tasks/sqflitetasks/allnotes.dart';
import 'package:demo_app/app_screens/sirali_tasks/sqflitetasks/notepadentryscreen.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final actions = <_HomeAction>[
      _HomeAction(
        title: 'Chess Board',
        subtitle: 'Play and explore',
        icon: Icons.grid_on_rounded,
        color: Colors.indigo,
        builder: (_) => ChessBoard(),
      ),
      _HomeAction(
        title: 'CGPA Calculator',
        subtitle: 'Calculate your GPA',
        icon: Icons.school_rounded,
        color: Colors.deepPurple,
        builder: (_) => CGPACalculator(),
      ),
      _HomeAction(
        title: 'BMI Calculator',
        subtitle: 'Check your health',
        icon: Icons.monitor_weight_rounded,
        color: Colors.teal,
        builder: (_) => BMICalculator(),
      ),
      _HomeAction(
        title: 'Traffic Violation',
        subtitle: 'Review traffic fines',
        icon: Icons.traffic_rounded,
        color: Colors.red,
        builder: (_) => TraficViolationScreen(),
      ),
      _HomeAction(
        title: 'Budget Calculator',
        subtitle: 'Plan your budget',
        icon: Icons.account_balance_wallet_rounded,
        color: Colors.green,
        builder: (_) => BudgetCalculator(),
      ),
      _HomeAction(
        title: 'MCQs Question',
        subtitle: 'Practice questions',
        icon: Icons.quiz_rounded,
        color: Colors.orange,
        builder: (_) => MCQsQuestion(),
      ),
      _HomeAction(
        title: 'ListViewBuilder MCQs',
        subtitle: 'Browse MCQ lists',
        icon: Icons.list_alt_rounded,
        color: Colors.blue,
        builder: (_) => MCQSListViewBuilder(),
      ),
      _HomeAction(
        title: 'Bill Calculator',
        subtitle: 'Calculate a bill',
        icon: Icons.receipt_long_rounded,
        color: Colors.pink,
        builder: (_) => BillCalculator(),
      ),
      _HomeAction(
        title: 'Electricity Bill',
        subtitle: 'Estimate energy costs',
        icon: Icons.bolt_rounded,
        color: Colors.amber.shade800,
        builder: (_) => ElectricityBillCalScreen(),
      ),
      _HomeAction(
        title: 'Library Books',
        subtitle: 'Browse the library',
        icon: Icons.local_library_rounded,
        color: Colors.cyan.shade800,
        builder: (_) => LibraryBookScreen(),
      ),
      _HomeAction(
        title: 'Assignment 1',
        subtitle: 'Open assignment',
        icon: Icons.assignment_rounded,
        color: Colors.blueGrey,
        builder: (_) => const Assignment1Screen(),
      ),
      _HomeAction(
        title: 'Assignment 2',
        subtitle: 'Attendance via .NET API',
        icon: Icons.assignment_rounded,
        color: Colors.blueGrey,
        builder: (_) => const Assignment2Screen(),
      ),
      _HomeAction(
        title: 'NotePad',
        subtitle: 'NotePad App',
        icon: Icons.assignment_rounded,
        color: Colors.blueGrey,
        builder: (_) => NotePadEntryScreen(),
      ),
      _HomeAction(
        title: 'All Notes',
        subtitle: 'View saved notes',
        icon: Icons.notes_rounded,
        color: Colors.brown,
        builder: (_) => const AllNotesScreen(),
      ),
      _HomeAction(
        title: 'Expense Tracker',
        subtitle: 'Track your expenses',
        icon: Icons.attach_money_rounded,
        color: Colors.deepOrange,
        builder: (_) => const Expense(),
      ),
      _HomeAction(
        title: '.NET API Auth & Notes',
        subtitle: 'Login, Signup & Notes API',
        icon: Icons.cloud_sync_rounded,
        color: Colors.teal.shade700,
        builder: (_) => const ApiLoginScreen(),
      ),
      _HomeAction(
        title: '.NET API NotePad',
        subtitle: 'Direct API NotePad',
        icon: Icons.edit_note_rounded,
        color: Colors.indigo.shade700,
        builder: (_) => const ApiNotepadEntryScreen(),
      ),
      _HomeAction(
        title: 'Online API Consumptions',
        subtitle: 'Fetching API Data',
        icon: Icons.edit_note_rounded,
        color: Colors.indigo.shade700,
        builder: (_) => const OnlineAPIScreen(),
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'App List',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 700 ? 3 : 2;
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.green.shade700, Colors.green.shade900],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.green.withValues(alpha: 0.18),
                          blurRadius: 16,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Welcome!',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 25,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 7),
                              Text(
                                'Choose a tool or activity to get started.',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 12),
                        Icon(
                          Icons.widgets_rounded,
                          color: Colors.white,
                          size: 44,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Explore',
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: actions.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: columns == 2 ? 180 : 176,
                    ),
                    itemBuilder: (context, index) {
                      final action = actions[index];
                      return _ActionCard(
                        action: action,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: action.builder),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HomeAction {
  const _HomeAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.builder,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final WidgetBuilder builder;
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.action, required this.onTap});

  final _HomeAction action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: action.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(action.icon, color: action.color),
              ),
              const SizedBox(height: 12),
              Text(
                action.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                action.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
