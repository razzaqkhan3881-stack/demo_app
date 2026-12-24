import 'package:demo_app/app_screens/sirali_tasks/sqflitetasks/db.dart';
import 'package:flutter/material.dart';

class NotePadEntryScreen extends StatefulWidget {
  const NotePadEntryScreen({super.key});

  @override
  State<NotePadEntryScreen> createState() => _NotePadEntryScreenState();
}

class _NotePadEntryScreenState extends State<NotePadEntryScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  Db db = Db();

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> addNotes() async {
    await db.insertNote({
      'title': titleController.text,
      'description': descriptionController.text,
    });
    if (!mounted) return;
    titleController.clear();
    descriptionController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Note saved')),
    );
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NotePad Entry'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Title:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Enter title here...',
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Notes:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descriptionController,
                maxLines: 10,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Type your notes here...',
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: addNotes,
                child: const Text('Save'),
              ),
            ],
          ), 
        ),
      ),
    );
  }
}