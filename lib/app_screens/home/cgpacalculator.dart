import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CGPACalculator extends StatefulWidget {
  const CGPACalculator({super.key});

  @override
  State<CGPACalculator> createState() => _CGPACalculatorState();
}

class _CGPACalculatorState extends State<CGPACalculator> {
  static const _subjectCount = 6;

  final _formKey = GlobalKey<FormState>();
  final _subjectControllers = List.generate(
    _subjectCount,
    (_) => TextEditingController(),
  );
  final _creditControllers = List.generate(
    _subjectCount,
    (_) => TextEditingController(),
  );
  final _qualityPointControllers = List.generate(
    _subjectCount,
    (_) => TextEditingController(),
  );

  double? _result;
  double? _totalCredits;
  double? _totalQualityPoints;

  bool _rowHasInput(int index) =>
      _subjectControllers[index].text.trim().isNotEmpty ||
      _creditControllers[index].text.trim().isNotEmpty ||
      _qualityPointControllers[index].text.trim().isNotEmpty;

  @override
  void dispose() {
    for (final controller in [
      ..._subjectControllers,
      ..._creditControllers,
      ..._qualityPointControllers,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  String? _validateSubject(int index, String? value) {
    if (!_rowHasInput(index)) return null;
    if (value == null || value.trim().isEmpty) return 'Enter a subject';
    return null;
  }

  String? _validateCredit(int index, String? value) {
    if (!_rowHasInput(index)) return null;
    final credit = double.tryParse(value?.trim() ?? '');
    if (credit == null || !credit.isFinite || credit <= 0) {
      return 'Enter credits > 0';
    }
    return null;
  }

  String? _validateQualityPoints(int index, String? value) {
    if (!_rowHasInput(index)) return null;
    final points = double.tryParse(value?.trim() ?? '');
    if (points == null || !points.isFinite || points < 0) {
      return 'Enter points ≥ 0';
    }
    return null;
  }

  void _calculate() {
    if (!_formKey.currentState!.validate()) return;

    final activeRows = List.generate(
      _subjectCount,
      (index) => index,
    ).where(_rowHasInput).toList();
    if (activeRows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter at least one subject')),
      );
      return;
    }

    final totalCredits = activeRows.fold<double>(
      0,
      (total, index) =>
          total + double.parse(_creditControllers[index].text.trim()),
    );
    final totalQualityPoints = activeRows.fold<double>(
      0,
      (total, index) =>
          total + double.parse(_qualityPointControllers[index].text.trim()),
    );
    final cgpa = totalQualityPoints / totalCredits;
    if (!cgpa.isFinite) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to calculate CGPA from these values'),
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _result = cgpa;
      _totalCredits = totalCredits;
      _totalQualityPoints = totalQualityPoints;
    });
  }

  void _clear() {
    for (final controller in [
      ..._subjectControllers,
      ..._creditControllers,
      ..._qualityPointControllers,
    ]) {
      controller.clear();
    }
    _formKey.currentState?.reset();
    setState(() {
      _result = null;
      _totalCredits = null;
      _totalQualityPoints = null;
    });
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildSubjectCard(int index) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Subject ${index + 1}',
              style: TextStyle(
                color: Colors.deepPurple.shade700,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _subjectControllers[index],
              textCapitalization: TextCapitalization.words,
              validator: (value) => _validateSubject(index, value),
              decoration: InputDecoration(
                labelText: 'Subject name',
                hintText: 'e.g. Mathematics',
                prefixIcon: const Icon(Icons.menu_book_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildNumberField(
                    controller: _creditControllers[index],
                    label: 'Credits',
                    hint: 'e.g. 3',
                    validator: (value) => _validateCredit(index, value),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildNumberField(
                    controller: _qualityPointControllers[index],
                    label: 'Quality points',
                    hint: 'e.g. 12',
                    validator: (value) => _validateQualityPoints(index, value),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final result = _result!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple.shade600, Colors.deepPurple.shade900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.school_rounded, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'Your CGPA',
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            result.toStringAsFixed(2),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Divider(color: Colors.white.withValues(alpha: 0.3)),
          const SizedBox(height: 8),
          Text(
            '${_totalQualityPoints!.toStringAsFixed(2)} quality points ÷ '
            '${_totalCredits!.toStringAsFixed(2)} credits',
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        title: const Text(
          'CGPA Calculator',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.deepPurple.shade600,
                      Colors.deepPurple.shade800,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.auto_graph_rounded,
                      color: Colors.white,
                      size: 38,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Calculate your CGPA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Add subjects, credits and quality points.',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Subject details',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Leave unused subject rows empty.',
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 12),
              ...List.generate(
                _subjectCount,
                (index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildSubjectCard(index),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _clear,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Clear'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _calculate,
                      icon: const Icon(Icons.calculate_rounded),
                      label: const Text('Calculate CGPA'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple.shade700,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_result != null) ...[
                const SizedBox(height: 18),
                _buildResultCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
