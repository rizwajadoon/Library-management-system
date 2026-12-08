import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/book.dart';

class EditScreen extends StatefulWidget {
  final Book book;

  const EditScreen({super.key, required this.book});

  @override
  State<EditScreen> createState() => _EditScreenState();
}

class _EditScreenState extends State<EditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _authorController;
  late TextEditingController _isbnController;
  late TextEditingController _categoryController;
  late TextEditingController _copiesController;
  late TextEditingController _yearController;

  bool _isLoading = false;

  final List<String> _categories = [
    'Computing',
    'Fiction',
    'Science',
    'Mathematics',
    'History',
    'Engineering',
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.book.title);
    _authorController = TextEditingController(text: widget.book.author);
    _isbnController = TextEditingController(text: widget.book.isbn);
    _categoryController = TextEditingController(text: widget.book.category);
    _copiesController = TextEditingController(text: widget.book.copies.toString());
    _yearController = TextEditingController(text: widget.book.year.toString());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _isbnController.dispose();
    _categoryController.dispose();
    _copiesController.dispose();
    _yearController.dispose();
    super.dispose();
  }

  Future<void> _updateBook() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final isbn = widget.book.isbn;
      final updatedTitle = _titleController.text.trim();
      final updatedAuthor = _authorController.text.trim();
      final updatedCategory = _categoryController.text.trim();
      final updatedCopies = int.parse(_copiesController.text.trim());
      final updatedYear = int.parse(_yearController.text.trim());

      // Save changes with .update() so only changed fields are written + updatedOn server timestamp
      await FirebaseFirestore.instance.collection('books').doc(isbn).update({
        'title': updatedTitle,
        'author': updatedAuthor,
        'category': updatedCategory,
        'copies': updatedCopies,
        'year': updatedYear,
        'updatedOn': FieldValue.serverTimestamp(),
      });

      final updatedBook = widget.book.copyWith(
        title: updatedTitle,
        author: updatedAuthor,
        category: updatedCategory,
        copies: updatedCopies,
        year: updatedYear,
        updatedOn: DateTime.now(), // Local representation of update time
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Book updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );

      // Return updated book to Details screen
      Navigator.pop(context, updatedBook);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update book: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Book'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.book),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Title must not be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _authorController,
                decoration: const InputDecoration(
                  labelText: 'Author *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Author must not be empty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _isbnController,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'ISBN (Read-only)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.qr_code),
                  filled: true,
                  fillColor: Colors.black12,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _categories.contains(_categoryController.text)
                    ? _categoryController.text
                    : _categories.first,
                decoration: const InputDecoration(
                  labelText: 'Category *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categories.map((cat) {
                  return DropdownMenuItem(
                    value: cat,
                    child: Text(cat),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() {
                      _categoryController.text = val;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _copiesController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Copies (0 or more) *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.copy),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Copies must not be empty';
                  }
                  final copies = int.tryParse(value.trim());
                  if (copies == null || copies < 0) {
                    return 'Copies must be a whole number of 0 or more';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _yearController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Publication Year *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Year must not be empty';
                  }
                  final year = int.tryParse(value.trim());
                  final currentYear = DateTime.now().year;
                  if (year == null || year < 1900 || year > currentYear) {
                    return 'Year must be between 1900 and $currentYear';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _updateBook,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.update),
                label: Text(
                  _isLoading ? 'Updating...' : 'Save Changes',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
