import 'package:demo_app/database/dbhelper.dart';
import 'package:demo_app/model/bmi.dart';
import 'package:flutter/material.dart';

class BmiRecords extends StatefulWidget {
  const BmiRecords({super.key});

  @override
  State<BmiRecords> createState() => _BmiRecordsState();
}

class _BmiRecordsState extends State<BmiRecords> {
  final _dbHelper = DBHelper();
  late Future<List<Bmi>> _recordsFuture;

  @override
  void initState() {
    super.initState();
    _recordsFuture = _dbHelper.getAllBMI();
  }

  void _reloadRecords() {
    setState(() {
      _recordsFuture = _dbHelper.getAllBMI();
    });
  }

  String _categoryFor(double bmi) {
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal weight';
    if (bmi < 30) return 'Overweight';
    return 'Obesity';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BMI Records'),
        actions: [
          IconButton(
            tooltip: 'Refresh records',
            onPressed: _reloadRecords,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Bmi>>(
        future: _recordsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Could not load BMI records: ${snapshot.error}'),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _reloadRecords,
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            );
          }

          final records = snapshot.data ?? const <Bmi>[];
          if (records.isEmpty) {
            return const Center(child: Text('No BMI records saved yet.'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              final records = _dbHelper.getAllBMI();
              setState(() {
                _recordsFuture = records;
              });
              await records;
            },
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];
                final bmi =
                    record.weight /
                    ((record.height / 100) * (record.height / 100));

                return Card(
                  child: ListTile(
                    title: Text(
                      record.name,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('${record.height} cm • ${record.weight} kg'),
                    trailing: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          bmi.toStringAsFixed(2),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(_categoryFor(bmi)),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
