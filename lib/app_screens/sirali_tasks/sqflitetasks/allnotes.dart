import 'package:demo_app/app_screens/sirali_tasks/sqflitetasks/db.dart';
import 'package:demo_app/app_screens/sirali_tasks/sqflitetasks/notepadmodel.dart';
import 'package:flutter/material.dart';

class AllNotesScreen extends StatefulWidget {
  const AllNotesScreen({super.key});

  @override
  State<AllNotesScreen> createState() => _AllNotesScreenState();
}

class _AllNotesScreenState extends State<AllNotesScreen> {
  Db db = Db();
  final List<Notepadmodel> notepadList = [];
  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final notes = await db.getNotes();
    if (!mounted) return;
    setState(() {
      notepadList.clear();
      notepadList.addAll(notes.map((note) => Notepadmodel.fromMap(note)));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Notes'),
      ),
      body: ListView.builder(
        itemCount: notepadList.length,
        itemBuilder: (context, index) {
          final note = notepadList[index];
          return ListTile(
            title: Text(note.title),
            subtitle: Text(note.description),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                await db.deleteNote(note.id);
                _loadNotes();
              },
            ),
          );
        },
      )
    );
  }
}