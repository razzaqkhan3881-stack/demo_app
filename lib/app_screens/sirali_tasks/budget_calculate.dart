import 'package:flutter/material.dart';

class BudgetCalculator extends StatefulWidget {
  const BudgetCalculator({super.key});

  @override
  State<BudgetCalculator> createState() => _BudgetCalculatorState();
}

class _BudgetCalculatorState extends State<BudgetCalculator> {
  List<Map<String, dynamic>> budgetItems = [
    {
      'title': '5000000',
      'cars': [
        {'isCivic': true, 'isCity': false, 'isFortuner': false},
      ],
    },
    {
      'title': '1000000',
      'cars': [
        {'isCivic': false, 'isCity': true, 'isFortuner': false},
      ],
    },
    {
      'title': '1500000',
      'cars': [
        {'isMercedes': true, 'isBMW': false, 'isAudi': false},
      ],
    },
    {
      'title': '1500000',
      'cars': [
        {'isMercedes': true, 'isBMW': false, 'isAudi': false},
      ],
    },
    {
      'title': '1500000',
      'cars': [
        {'isMercedes': true, 'isBMW': false, 'isAudi': false},
      ],
    },
    {
      'title': '1500000',
      'cars': [
        {'isMercedes': true, 'isBMW': false, 'isAudi': false},
      ],
    },
    {
      'title': '1500000',
      'cars': [
        {'isMercedes': true, 'isBMW': false, 'isAudi': false},
      ],
    },
    {
      'title': '1500000',
      'cars': [
        {'isMercedes': true, 'isBMW': false, 'isAudi': false},
      ],
    },
    {
      'title': '1500000',
      'cars': [
        {'isMercedes': true, 'isBMW': false, 'isAudi': false},
      ],
    },
  ];
  int totalBudget = 15000000;
  int calculatedBudget = 0;
  String message = '';
  Color messageColor = Colors.black;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Budget Calculator')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              const Text(
                'Total Budget : 15,000,000',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              Expanded(
                child: ListView.builder(
                  itemCount: budgetItems.length,
                  itemBuilder: (context, index) {
                    final item = budgetItems[index];

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Budget: PKR ${item['title']}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            ...List.generate(item['cars'].length, (carIndex) {
                              final car = item['cars'][carIndex];

                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: car.entries.map<Widget>((entry) {
                                    return Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Checkbox(
                                          value: entry.value as bool? ?? false,
                                          onChanged: (bool? value) {
                                            setState(() {
                                              car[entry.key] = value ?? false;
                                            });
                                          },
                                        ),
                                        Text(entry.key.replaceFirst('is', '')),
                                        const SizedBox(width: 10),
                                        
                                      ],
                                    );
                                  }).toList(),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  calculatedBudget =
                      0; // Reset calculated budget before calculation

                  for (var item in budgetItems) {
                    final int budget = int.parse(item['title']);

                    final cars = item['cars'] as List<Map<String, dynamic>>;

                    for (var car in cars) {
                      for (var entry in car.entries) {
                        if (entry.value == true) {
                          calculatedBudget += budget;
                        }
                      }
                    }
                  }

                  if (calculatedBudget < totalBudget) {
                    message =
                        'Total Budget: PKR ${calculatedBudget.toString()} Under Budget';
                    messageColor = Colors.orange;
                  } else if (calculatedBudget == totalBudget) {
                    message =
                        'Total Budget: PKR ${calculatedBudget.toString()} Exact';
                    messageColor = Colors.green;
                  } else {
                    message =
                        'Total Budget: PKR ${calculatedBudget.toString()} Over Budget';
                    messageColor = Colors.red; 
                  }
                  setState(() {
                    // Update the UI with the calculated budget and message
                  });
                },
                child: const Text('Calculate Total Budget'),
              ),
              calculatedBudget == 0
                  ? Container()
                  : Card(
                      color: Colors.grey[200],
                      elevation: 3,
                      margin: const EdgeInsets.only(top: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Budget Summary',
                              style: TextStyle(
                                color: messageColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Total Budget: PKR ${totalBudget.toString()}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: messageColor,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              message,
                              style: TextStyle(
                                fontSize: 16,
                                color: messageColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
