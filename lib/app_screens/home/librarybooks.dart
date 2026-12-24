import 'package:demo_app/model/global.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

class LibraryBookScreen extends StatefulWidget {
  const LibraryBookScreen({super.key});

  @override
  State<LibraryBookScreen> createState() => _LibraryBookScreenState();
}

class _LibraryBookScreenState extends State<LibraryBookScreen> {
  final _departmentValue = ValueNotifier<String?>(null);
  final _categoryValue = ValueNotifier<String?>(null);
  List<String> _categories = [];
  List<Map<String, dynamic>> _books = [];

  List<String> get _departments => libraryData
      .map((record) => record['department'] as String)
      .toSet()
      .toList();

  @override
  void dispose() {
    _departmentValue.dispose();
    _categoryValue.dispose();
    super.dispose();
  }

  void _selectDepartment(String? department) {
    _departmentValue.value = department;
    _categoryValue.value = null;
    setState(() {
      _categories = department == null
          ? []
          : libraryData
                .where((record) => record['department'] == department)
                .map((record) => record['category'] as String)
                .toSet()
                .toList();
      _books = [];
    });
  }

  void _selectCategory(String? category) {
    if (category == null) return;

    _categoryValue.value = category;
    final selectedBooks = libraryData
        .where(
          (record) =>
              record['department'] == _departmentValue.value &&
              record['category'] == category,
        )
        .expand(
          (record) => (record['books'] as List<dynamic>)
              .whereType<Map<String, dynamic>>(),
        )
        .toList();

    setState(() {
      _books = selectedBooks;
    });
  }

  Widget _buildDropdown({
    required String hint,
    required ValueNotifier<String?> valueNotifier,
    required List<String> options,
    required ValueChanged<String?>? onChanged,
  }) {
    return DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        hint: Text(
          hint,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
        ),
        isExpanded: true,
        buttonStyleData: ButtonStyleData(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        iconStyleData: IconStyleData(
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.green.shade700),
        ),
        dropdownStyleData: DropdownStyleData(
          maxHeight: 280,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        menuItemStyleData: const MenuItemStyleData(
          padding: EdgeInsets.symmetric(horizontal: 14),
        ),
        valueListenable: valueNotifier,
        items: options
            .map(
              (option) => DropdownItem<String>(
                value: option,
                child: Text(option, overflow: TextOverflow.ellipsis),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildFilterCard() {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Theme.of(context).colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Find a book',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Text(
              'Department',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            _buildDropdown(
              hint: 'Select department',
              valueNotifier: _departmentValue,
              options: _departments,
              onChanged: _selectDepartment,
            ),
            const SizedBox(height: 14),
            Text(
              'Category',
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 7),
            _buildDropdown(
              hint: _departmentValue.value == null
                  ? 'Choose a department first'
                  : 'Select category',
              valueNotifier: _categoryValue,
              options: _categories,
              onChanged: _categories.isEmpty ? null : _selectCategory,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasCategory = _categoryValue.value != null;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hasCategory ? Icons.menu_book_outlined : Icons.search_rounded,
              size: 52,
              color: Colors.green.shade300,
            ),
            const SizedBox(height: 12),
            Text(
              hasCategory
                  ? 'No books found in this category.'
                  : 'Choose a department and category to browse books.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library Books'),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade700, Colors.green.shade900],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.local_library_outlined,
                      color: Colors.white,
                      size: 38,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Explore the library',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Browse books by department and category',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              _buildFilterCard(),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Available books',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (_books.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${_books.length}',
                        style: TextStyle(
                          color: Colors.green.shade800,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _books.isEmpty
                    ? _buildEmptyState()
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 16),
                        itemCount: _books.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final book = _books[index];
                          return Card(
                            elevation: 0,
                            margin: EdgeInsets.zero,
                            color: Theme.of(context).colorScheme.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(color: Colors.grey.shade200),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: Colors.green.shade50,
                                child: Icon(
                                  Icons.menu_book_rounded,
                                  color: Colors.green.shade700,
                                ),
                              ),
                              title: Text(
                                book['title'] as String,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text('by ${book['author'] as String}'),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
