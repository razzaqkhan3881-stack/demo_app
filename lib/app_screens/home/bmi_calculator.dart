import 'package:demo_app/database/dbhelper.dart';
import 'package:demo_app/app_screens/home/bmirecords.dart';
import 'package:demo_app/model/bmi.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BMICalculator extends StatefulWidget {
  const BMICalculator({super.key});

  @override
  State<BMICalculator> createState() => _BMICalculatorState();
}

class _BMICalculatorState extends State<BMICalculator> {
  final _formKey = GlobalKey<FormState>();
  final _dbHelper = DBHelper();
  final _nameController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  String? _bmiResult;
  String _message = '';
  Color _color = Colors.white;

  @override
  void dispose() {
    _nameController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  String? _validatePositiveNumber(String? value, String label) {
    final number = double.tryParse(value?.trim() ?? '');
    if (number == null || !number.isFinite || number <= 0) {
      return 'Enter a valid $label greater than zero';
    }
    return null;
  }

  String _categoryFor(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal weight';
    if (bmi < 30) return 'Overweight';
    return 'Obesity';
  }

  Color _colorFor(double bmi) {
    if (bmi < 18.5) return Colors.amber.shade800;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.orange;
    return Colors.red;
  }

  Future<void> _calculateBMI() async {
    if (!_formKey.currentState!.validate()) return;

    final height = double.parse(_heightController.text.trim());
    final weight = double.parse(_weightController.text.trim());
    final bmi = weight / ((height / 100) * (height / 100));
    if (!bmi.isFinite || bmi <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter realistic height and weight values'),
        ),
      );
      return;
    }
    final category = _categoryFor(bmi);

    setState(() {
      _bmiResult = bmi.toStringAsFixed(2);
      _message = category;
      _color = _colorFor(bmi);
    });

    try {
      await _dbHelper.insertBMI(
        Bmi(name: _nameController.text.trim(), height: height, weight: weight),
      );
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const BmiRecords()),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save BMI record: $error')),
      );
    }
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required TextInputType keyboardType,
    String? Function(String?)? validator,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20, left: 20, right: 20),
      child: TextFormField(
        
        controller: controller,
        style: const TextStyle(fontSize: 20),
        decoration: InputDecoration(
          
          border: const OutlineInputBorder(),
          labelText: label,
        ),
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        validator: validator,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BMI Calculator'),
        actions: [
          IconButton(
            tooltip: 'BMI records',
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BmiRecords()),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildInput(
                  controller: _nameController,
                  label: 'Name',
                  keyboardType: TextInputType.text,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Enter a name'
                      : null,
                ),
                _buildInput(
                  controller: _heightController,
                  label: 'Height (in cm)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  validator: (value) =>
                      _validatePositiveNumber(value, 'height'),
                ),
                _buildInput(
                  controller: _weightController,
                  label: 'Weight (in kg)',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  validator: (value) =>
                      _validatePositiveNumber(value, 'weight'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 15,
                    ),
                    textStyle: const TextStyle(fontSize: 18),
                  ),
                  onPressed: _calculateBMI,
                  child: const Text('Calculate BMI'),
                ),
                if (_bmiResult != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Your BMI is: $_bmiResult',
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 4),
                  Text(_message, style: TextStyle(fontSize: 18, color: _color)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
