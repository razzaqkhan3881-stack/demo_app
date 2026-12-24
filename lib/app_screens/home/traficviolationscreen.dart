import 'package:flutter/material.dart';

class TraficViolationScreen extends StatefulWidget {
  const TraficViolationScreen({super.key});

  @override
  State<TraficViolationScreen> createState() => _TraficViolationScreenState();
}

class _TraficViolationScreenState extends State<TraficViolationScreen> {
  List<Map<String,dynamic>> vlist=[
                                   {'title':'Helmet','isViolated':true,'fine':1000},
                                   {'title':'Signal','isViolated':false,'fine':2000},
                                   {'title':'Red Light','isViolated':true,'fine':1000},
                                   {'title':'Seat Belt','isViolated':false,'fine':2000},
                                   {'title':'Speeding','isViolated':true,'fine':1000},
                                   {'title':'Running Red Light','isViolated':false,'fine':2000},
                                   {'title':'Honking','isViolated':true,'fine':1000},
                                   {'title':'Signal','isViolated':false,'fine':2000},
                                   {'title':'Helmet','isViolated':true,'fine':1000},
                                   {'title':'Signal','isViolated':false,'fine':2000},
                                   {'title':'Helmet','isViolated':true,'fine':1000},
                                   {'title':'Signal','isViolated':false,'fine':2000},
                                   {'title':'Helmet','isViolated':true,'fine':1000}
                                   ];
                                  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Traffic Violation'),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: vlist.length,
              itemBuilder: (context, index) {
                final violation = vlist[index];
                return ListTile(
                  leading: Checkbox(
                    value: violation['isViolated'],
                    onChanged: (value) {
                      setState(() {
                        violation['isViolated'] = value;
                      });
                    },
                  ),
                  title: Text(violation['title']),
                  trailing: Text('Fine: ${violation['fine']}'),
                );
              },
            ),
          ),
         Container(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: () {
                int totalFine = 0;
                for (var violation in vlist) {
                  if (violation['isViolated'] == true) {
                    totalFine += violation['fine']as int;
                  }
                }
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Total Fine'),
                    content: Text('Total Fine Amount: $totalFine'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Calculate Total Fine'),
            ),
          ),
        ],
      )
    );
  }
}