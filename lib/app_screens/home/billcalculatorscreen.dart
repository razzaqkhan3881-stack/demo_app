import 'package:demo_app/model/billItem.dart';
import 'package:flutter/material.dart';

class BillCalculator extends StatefulWidget {
  const BillCalculator({super.key});

  @override
  State<BillCalculator> createState() => _BillCalculatorState();
}

class _BillCalculatorState extends State<BillCalculator> {
  String selectedOption = 'Regular';

  List<Map<String, dynamic>> checkBoxlist = [
    {'title': 'Apply Discount[10%', 'value': true},
    {'title': 'Apply Tax[5%]', 'value': true},
    {'title': 'Loyalty Points', 'value': false},
  ];

  List<Map<String, dynamic>> radioOptions = [
    {'title': 'Regular', 'value': 'Regular'},
    {'title': 'Member', 'value': 'Member'},
    {'title': 'Wholesale', 'value': 'Wholesale'},
  ];

  final List<Color> _avatarPalette = const [
    Color(0xFFE91E63), // pink
    Color(0xFFFF9800), // orange
    Color(0xFF2196F3), // blue
    Color(0xFF4CAF50), // green
    Color(0xFF9C27B0), // purple
  ];

  List<BillItem> items = [];

  bool get _applyDiscount => checkBoxlist[0]['value'] as bool;
  bool get _applyTax => checkBoxlist[1]['value'] as bool;

  double get _subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get _discount => _applyDiscount ? _subtotal * 0.10 : 0;
  double get _tax => _applyTax ? (_subtotal - _discount) * 0.05 : 0;
  double get _grandTotal => _subtotal - _discount + _tax;

  String _rs(double value) => 'Rs. ${value.toStringAsFixed(0)}';

  // These only ever touch an existing row in the Items (List) section —
  // index is the item's position in `items`.
  void _incrementQty(int index) {
    setState(() => items[index].quantity++);
  }

  void _decrementQty(int index) {
    setState(() {
      if (items[index].quantity > 1) {
        items[index].quantity--;
      }
    });
  }

  void _deleteItem(int index) {
    setState(() => items.removeAt(index));
  }

  void _clearAll() {
    setState(() => items.clear());
  }

  void _addItem() async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    int dialogQuantity = 1;

    final result = await showDialog<Map<String, dynamic>>(
      barrierDismissible: false,
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                children: [
                  const Icon(Icons.add, color: Colors.blue),
                  const SizedBox(width: 8),
                  const Expanded(child: Text('Add New Item')),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.grey),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Item Name',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Price (Rs.)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    TextField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Quantity',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    IncDecButton(
                      quantity: dialogQuantity,
                      onDecrement: () {
                        if (dialogQuantity > 1) {
                          setDialogState(() => dialogQuantity--);
                        }
                      },
                      onIncrement: () {
                        setDialogState(() => dialogQuantity++);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final price = double.tryParse(priceController.text.trim());
                    if (name.isEmpty || price == null) return;
                    Navigator.pop(context, {
                      'name': name,
                      'price': price,
                      'quantity': dialogQuantity,
                    });
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        items.add(
          BillItem(
            name: result['name'] as String,
            price: result['price'] as double,
            quantity: result['quantity'] as int,
            color: _avatarPalette[items.length % _avatarPalette.length],
          ),
        );
      });
    }
  }

  void _calculateBill() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Total: ${_rs(_grandTotal)}')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bill Calculator'),
            Text(
              'Add items to calculate your total',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.normal),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.person, color: Colors.blue),
                  SizedBox(width: 10),
                  Text(
                    'Customer Type',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(radioOptions.length, (index) {
                  return Row(
                    children: [
                      Radio<String>(
                        fillColor: WidgetStateProperty.all(Colors.blue),
                        value: radioOptions[index]['value'],
                        groupValue: selectedOption,
                        onChanged: (value) {
                          setState(() {
                            selectedOption = value!;
                          });
                        },
                      ),
                      Text(radioOptions[index]['title']),
                    ],
                  );
                }),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Icon(Icons.settings, color: Colors.blue),
                  SizedBox(width: 10),
                  Text(
                    'Additional Options',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: List.generate(checkBoxlist.length, (index) {
                    return Padding(
                      padding: EdgeInsets.only(
                        right: index == checkBoxlist.length - 1 ? 0 : 14,
                      ),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            checkBoxlist[index]['value'] =
                                !(checkBoxlist[index]['value'] as bool);
                          });
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: Checkbox(
                                fillColor: WidgetStateProperty.all(Colors.blue),
                                value: checkBoxlist[index]['value'],
                                onChanged: (value) {
                                  setState(
                                    () =>
                                        checkBoxlist[index]['value'] = value!,
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              checkBoxlist[index]['title'],
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.list, color: Colors.blue),
                      SizedBox(width: 10),
                      Text(
                        'Items (List)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: _addItem,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add Item'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(
                      'No items yet. Tap "Add Item" to get started.',
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Card(
                      elevation: 1,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: item.color.withValues(alpha: 0.15),
                              foregroundColor: item.color,
                              child: Text(
                                item.name.isNotEmpty
                                    ? item.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    _rs(item.price),
                                    style: TextStyle(
                                      color: Colors.grey.shade600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IncDecButton(
                              quantity: item.quantity,
                              onDecrement: () => _decrementQty(index),
                              onIncrement: () => _incrementQty(index),
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 64,
                              child: Text(
                                _rs(item.total),
                                textAlign: TextAlign.right,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              onPressed: () => _deleteItem(index),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 16),
              Card(
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.receipt_long, color: Colors.green),
                          SizedBox(width: 8),
                          Text(
                            'Bill Details',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      BillRow(label: 'Subtotal', value: _rs(_subtotal)),
                      if (_applyDiscount)
                        BillRow(
                          label: 'Discount (10%)',
                          value: '-${_rs(_discount)}',
                          valueColor: Colors.red,
                        ),
                      if (_applyTax)
                        BillRow(label: 'Tax (5%)', value: _rs(_tax)),
                      const Divider(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Amount',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _rs(_grandTotal),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _calculateBill,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.calculate_outlined),
                      label: const Text('Calculate Bill'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _clearAll,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.delete_sweep_outlined),
                      label: const Text('Clear All'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ignore: non_constant_identifier_names
Row IncDecButton({
  required int quantity,
  required VoidCallback onDecrement,
  required VoidCallback onIncrement,
}) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      iconButton(icon: Icons.remove, onTap: onDecrement),
      SizedBox(
        width: 22,
        child: Text(
          '$quantity',
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      iconButton(icon: Icons.add, onTap: onIncrement),
    ],
  );
}

InkWell iconButton({required IconData icon, required VoidCallback onTap}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(6),
    child: Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(icon, size: 14, color: Colors.black87),
    ),
  );
}

// ignore: non_constant_identifier_names
Padding BillRow({
  required String label,
  required String value,
  Color? valueColor,
}) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: valueColor ?? Colors.black87,
          ),
        ),
      ],
    ),
  );
}