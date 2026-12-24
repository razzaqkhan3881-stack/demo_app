import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ElectricityBillCalScreen extends StatefulWidget {
  const ElectricityBillCalScreen({super.key});

  @override
  State<ElectricityBillCalScreen> createState() =>
      _ElectricityBillCalScreenState();
}

class _ElectricityBillCalScreenState extends State<ElectricityBillCalScreen> {
  static const _consumerTypes = ['Domestic', 'Commercial', 'Industrial'];

  final _formKey = GlobalKey<FormState>();
  final _unitsController = TextEditingController();
  final _rateController = TextEditingController();
  final _consumerType = ValueNotifier<String?>(null);

  double? _estimatedBill;
  double? _unitsUsed;
  double? _ratePerUnit;

  @override
  void dispose() {
    _unitsController.dispose();
    _rateController.dispose();
    _consumerType.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value, String label) {
    final amount = double.tryParse(value?.trim() ?? '');
    if (amount == null || !amount.isFinite || amount <= 0) {
      return 'Enter a valid $label greater than zero';
    }
    return null;
  }

  void _calculateBill() {
    if (_consumerType.value == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select a consumer type')));
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final units = double.parse(_unitsController.text.trim());
    final rate = double.parse(_rateController.text.trim());
    final total = units * rate;
    if (!total.isFinite) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('The entered values are too large')),
      );
      return;
    }

    setState(() {
      _unitsUsed = units;
      _ratePerUnit = rate;
      _estimatedBill = total;
    });
  }

  void _clearForm() {
    _formKey.currentState?.reset();
    _unitsController.clear();
    _rateController.clear();
    _consumerType.value = null;
    setState(() {
      _estimatedBill = null;
      _unitsUsed = null;
      _ratePerUnit = null;
    });
  }

  Widget _buildAmountField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
      validator: (value) => _validateAmount(value, label.toLowerCase()),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final total = _estimatedBill!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade700, Colors.green.shade900],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.receipt_long_rounded, color: Colors.white),
              SizedBox(width: 8),
              Text(
                'Estimated bill',
                style: TextStyle(color: Colors.white70, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Rs. ${total.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          Divider(color: Colors.white.withValues(alpha: 0.3)),
          const SizedBox(height: 8),
          _resultDetail('Consumer type', _consumerType.value!),
          const SizedBox(height: 6),
          _resultDetail(
            'Usage and rate',
            '${_unitsUsed!.toStringAsFixed(2)} units × '
                'Rs. ${_ratePerUnit!.toStringAsFixed(2)}',
          ),
          const SizedBox(height: 12),
          const Text(
            'Estimate excludes taxes and additional utility charges.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _resultDetail(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: Colors.white70)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Electricity Bill Calculator',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 38,
                      color: Colors.green.shade800,
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimate your electricity cost',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Enter your usage and rate per unit.',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Card(
                margin: EdgeInsets.zero,
                elevation: 0,
                color: Theme.of(context).colorScheme.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Bill details',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Consumer type',
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonHideUnderline(
                          child: DropdownButton2<String>(
                            isExpanded: true,
                            hint: Text(
                              'Select consumer type',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                            valueListenable: _consumerType,
                            items: _consumerTypes
                                .map(
                                  (type) => DropdownItem<String>(
                                    value: type,
                                    child: Text(type),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              _consumerType.value = value;
                              setState(() => _estimatedBill = null);
                            },
                            buttonStyleData: ButtonStyleData(
                              height: 54,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            dropdownStyleData: DropdownStyleData(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildAmountField(
                          controller: _unitsController,
                          label: 'Units consumed',
                          hint: 'e.g. 250',
                          icon: Icons.electric_meter_rounded,
                        ),
                        const SizedBox(height: 16),
                        _buildAmountField(
                          controller: _rateController,
                          label: 'Rate per unit (Rs.)',
                          hint: 'e.g. 30.50',
                          icon: Icons.currency_rupee_rounded,
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _clearForm,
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
                                onPressed: _calculateBill,
                                icon: const Icon(Icons.calculate_rounded),
                                label: const Text('Calculate bill'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green.shade700,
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
                      ],
                    ),
                  ),
                ),
              ),
              if (_estimatedBill != null) ...[
                const SizedBox(height: 20),
                _buildResultCard(),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
