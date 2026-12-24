import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class Expense extends StatefulWidget {
  const Expense({super.key});

  @override
  State<Expense> createState() => _ExpenseState();
}

class _ExpenseState extends State<Expense> {
  final expenseController = TextEditingController();
  final amountController = TextEditingController();
  final dateController = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<ExpenseHm> expenses = [];

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  @override
  void dispose() {
    expenseController.dispose();
    amountController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> _loadExpenses({bool orderByAmount = false}) async {
    final loaded = orderByAmount
        ? await _dbHelper.getExpensesOrderedByAmount()
        : await _dbHelper.getAllExpenses();
    if (!mounted) return;
    setState(() {
      expenses = loaded;
    });
  }

  Future<void> _saveExpense() async {
    final ename = expenseController.text.trim();
    final amountText = amountController.text.trim();
    final date = dateController.text.trim();

    if (ename.isEmpty || amountText.isEmpty || date.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount')),
      );
      return;
    }

    await _dbHelper.insertExpense(
      ExpenseHm(ename: ename, amount: amount, date: date),
    );
    if (!mounted) return;

    expenseController.clear();
    amountController.clear();
    dateController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Expense saved')),
    );
    await _loadExpenses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Expense Tracker')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              const Text('Expense'),
              const SizedBox(height: 8),
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Enter Expense',
                  border: OutlineInputBorder(),
                ),
                controller: expenseController,
              ),
              const SizedBox(height: 20),
              const Text('Amount'),
              const SizedBox(height: 8),
              TextFormField(
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Enter Amount',
                  border: OutlineInputBorder(),
                ),
                controller: amountController,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Text('Date', style: TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      readOnly: true,
                      onTap: () async {
                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2101),
                        );
                        if (pickedDate != null) {
                          setState(() {
                            dateController.text = pickedDate.toString().split(
                              ' ',
                            )[0];
                          });
                        }
                      },
                      controller: dateController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Enter Date',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saveExpense,
                child: const Text('SAVE'),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => _loadExpenses(),
                    child: const Text('View'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () => _loadExpenses(orderByAmount: true),
                    child: const Text('Order By Amount'),
                  ),
                ],
              ),
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: expenses.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Text(expenses[index].ename),
                    subtitle: Text(expenses[index].amount.toString()),
                    trailing: Text(expenses[index].date),
                  );
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}

class DatabaseHelper {
static Database? _db;
  static Future<Database>? _dbOpening;

  Future<Database> get db async {
    if (_db != null) return _db!;
    final opening = _dbOpening ??= initDB();
    try {
      return _db = await opening;
    } on Object {
      if (identical(_dbOpening, opening)) _dbOpening = null;
      rethrow;
    }
  }

  Future<Database> initDB() async {
    String path = p.join(await getDatabasesPath(), 'expense.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE expense(id INTEGER PRIMARY KEY AUTOINCREMENT, expenses TEXT, amount REAL, date TEXT)',
        );
      },
    );
  }

  Future<int> insertExpense(ExpenseHm exp) async {
    final dbClient = await db;
    return await dbClient.insert('expense', exp.toMap());
  }

  Future<List<ExpenseHm>> getAllExpenses() async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'expense',
      orderBy: 'id DESC',
    );
    return List.generate(maps.length, (i) => ExpenseHm.fromMap(maps[i]));
  }

  Future<List<ExpenseHm>> getExpensesOrderedByAmount() async {
    final dbClient = await db;
    final List<Map<String, dynamic>> maps = await dbClient.query(
      'expense',
      orderBy: 'amount DESC',
    );
    return List.generate(maps.length, (i) => ExpenseHm.fromMap(maps[i]));
  }
}



class ExpenseHm {
  final int? id; // Add an optional ID field
  final String ename;
  final double amount;
  final String date;
  ExpenseHm({
    this.id,
    required this.ename,
    required this.amount,
    required this.date,
  });
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'expenses': ename,
      'amount': amount,
      'date': date,
    };
  }

  factory ExpenseHm.fromMap(Map<String, dynamic> map) {
    return ExpenseHm(
      id: map['id'] as int?,
      ename: map['expenses'] as String,
      amount: (map['amount'] as num).toDouble(),
      date: map['date'] as String,
    );
  }
}
