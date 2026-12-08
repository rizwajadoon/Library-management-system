import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/book.dart';
import 'edit_screen.dart';

class DetailsScreen extends StatefulWidget {
  final Book book;

  const DetailsScreen({super.key, required this.book});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late Book _currentBook;

  @override
  void initState() {
    super.initState();
    _currentBook = widget.book;
  }

  Future<void> _incrementCopies() async {
    try {
      await FirebaseFirestore.instance
          .collection('books')
          .doc(_currentBook.isbn)
          .update({'copies': FieldValue.increment(1), 'updatedOn': FieldValue.serverTimestamp()});

      if (!mounted) return;
      setState(() {
        _currentBook = _currentBook.copyWith(
          copies: _currentBook.copies + 1,
          updatedOn: DateTime.now(),
        );
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error incrementing copies: $e')),
      );
    }
  }

  Future<void> _decrementCopies() async {
    if (_currentBook.copies <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Copies must never go below 0!')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('books')
          .doc(_currentBook.isbn)
          .update({'copies': FieldValue.increment(-1), 'updatedOn': FieldValue.serverTimestamp()});

      if (!mounted) return;
      setState(() {
        _currentBook = _currentBook.copyWith(
          copies: _currentBook.copies - 1,
          updatedOn: DateTime.now(),
        );
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error decrementing copies: $e')),
      );
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Book'),
        content: Text('Are you sure you want to delete "${_currentBook.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await FirebaseFirestore.instance
            .collection('books')
            .doc(_currentBook.isbn)
            .delete();

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Book deleted successfully')),
        );
        Navigator.pop(context, 'deleted'); // Return to Home
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete book: $e')),
        );
      }
    }
  }

  Future<void> _navigateToEdit() async {
    final result = await Navigator.push<Book>(
      context,
      MaterialPageRoute(
        builder: (context) => EditScreen(book: _currentBook),
      ),
    );

    if (result != null) {
      setState(() {
        _currentBook = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentBook.title),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _navigateToEdit,
            tooltip: 'Edit Book',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _confirmDelete,
            tooltip: 'Delete Book',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentBook.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.person, size: 18, color: Colors.grey),
                        const SizedBox(width: 6),
                        Text(
                          'Author: ${_currentBook.author}',
                          style: const TextStyle(fontSize: 16, color: Colors.black87),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    DetailRow(label: 'ISBN (Doc ID)', value: _currentBook.isbn),
                    DetailRow(label: 'Category', value: _currentBook.category),
                    DetailRow(label: 'Publication Year', value: _currentBook.year.toString()),
                    DetailRow(
                      label: 'Copies Available',
                      value: _currentBook.copies.toString(),
                      valueColor: _currentBook.copies > 0 ? Colors.green : Colors.red,
                    ),
                    DetailRow(
                      label: 'Added On',
                      value: _currentBook.addedOn != null
                          ? _currentBook.addedOn.toString().split('.')[0]
                          : 'N/A',
                    ),
                    DetailRow(
                      label: 'Updated On',
                      value: _currentBook.updatedOn != null
                          ? _currentBook.updatedOn.toString().split('.')[0]
                          : 'Not updated yet',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Manage Inventory (Copies)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _decrementCopies,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.remove),
                  label: const Text('Decrease Copy (-1)'),
                ),
                ElevatedButton.icon(
                  onPressed: _incrementCopies,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Increase Copy (+1)'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const DetailRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
