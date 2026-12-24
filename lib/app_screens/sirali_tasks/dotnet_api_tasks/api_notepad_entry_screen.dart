import 'package:demo_app/app_screens/sirali_tasks/dotnet_api_tasks/api_all_notes_screen.dart';
import 'package:demo_app/app_screens/sirali_tasks/dotnet_api_tasks/api_service.dart';
import 'package:flutter/material.dart';

class ApiNotepadEntryScreen extends StatefulWidget {
  final ApiUser? user;
  const ApiNotepadEntryScreen({super.key, this.user});

  @override
  State<ApiNotepadEntryScreen> createState() => _ApiNotepadEntryScreenState();
}

class _ApiNotepadEntryScreenState extends State<ApiNotepadEntryScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _addNote() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    if (title.isEmpty || description.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter title and notes')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ApiService.createNote(
        title: title,
        description: description,
        userId: widget.user!.id,
      );
      if (!mounted) return;
      _titleController.clear();
      _descriptionController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note saved to .NET API')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.user != null
              ? 'NotePad (${widget.user!.username})'
              : 'NotePad (.NET API)',
        ),
        actions: [
          IconButton(
            tooltip: 'All Notes',
            icon: const Icon(Icons.list_alt_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ApiAllNotesScreen(user: widget.user),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Title:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _titleController,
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
              const SizedBox(height: 8),
              TextField(
                controller: _descriptionController,
                maxLines: 10,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Type your notes here...',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: _isSaving ? null : _addNote,
                    child: _isSaving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ApiAllNotesScreen(user: widget.user),
                        ),
                      );
                    },
                    child: const Text('View All Notes'),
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
