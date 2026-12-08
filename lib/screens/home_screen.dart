import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/book.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchCategory = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // Seed sample books helper for testing Task 6 & overall functionality
  Future<void> _seedSampleBooks() async {
    final sampleBooks = [
      Book(
        title: 'Clean Code',
        author: 'Robert C. Martin',
        isbn: '9780132350884',
        category: 'Computing',
        copies: 5,
        year: 2008,
      ),
      Book(
        title: 'Design Patterns',
        author: 'Erich Gamma',
        isbn: '9780201633610',
        category: 'Computing',
        copies: 0,
        year: 1994,
      ),
      Book(
        title: 'The Pragmatic Programmer',
        author: 'Andrew Hunt',
        isbn: '9780201616224',
        category: 'Computing',
        copies: 3,
        year: 1999,
      ),
      Book(
        title: 'To Kill a Mockingbird',
        author: 'Harper Lee',
        isbn: '9780061120084',
        category: 'Fiction',
        copies: 0,
        year: 1960,
      ),
      Book(
        title: '1984',
        author: 'George Orwell',
        isbn: '9780451524935',
        category: 'Fiction',
        copies: 4,
        year: 1949,
      ),
      Book(
        title: 'A Brief History of Time',
        author: 'Stephen Hawking',
        isbn: '9780553380163',
        category: 'Science',
        copies: 2,
        year: 1988,
      ),
      Book(
        title: 'Cosmos',
        author: 'Carl Sagan',
        isbn: '9780345539434',
        category: 'Science',
        copies: 6,
        year: 1980,
      ),
      Book(
        title: 'Artificial Intelligence: A Modern Approach',
        author: 'Stuart Russell',
        isbn: '9780136042594',
        category: 'Computing',
        copies: 1,
        year: 2020,
      ),
    ];

    try {
      final batch = FirebaseFirestore.instance.batch();
      for (var book in sampleBooks) {
        final docRef = FirebaseFirestore.instance.collection('books').doc(book.isbn);
        final data = book.toFirestore();
        data['addedOn'] = FieldValue.serverTimestamp();
        batch.set(docRef, data);
      }
      await batch.commit();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seeded 8 sample books successfully!'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error seeding books: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library Book Manager'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.amber,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'Available'),
            Tab(text: 'Out of Stock'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_upload),
            onPressed: _seedSampleBooks,
            tooltip: 'Seed Sample Books',
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const UserAccountsDrawerHeader(
              accountName: Text('Library Staff Portal'),
              accountEmail: Text('admin@library.com'),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Colors.indigo, size: 40),
              ),
              decoration: BoxDecoration(color: Colors.indigo),
            ),
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context); // Close drawer
              },
            ),
            ListTile(
              leading: const Icon(Icons.add_box),
              title: const Text('Add Book'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/add');
              },
            ),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('About'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/about');
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(context); // Close drawer
                // Logout returns to Login with pushReplacementNamed
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search filter by category
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Filter by Category (e.g. Computing, Fiction, Science)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCategory.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchCategory = '';
                          });
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  _searchCategory = value.trim();
                });
              },
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildBookList(filterType: 'all', categoryQuery: _searchCategory),
                _buildBookList(filterType: 'available', categoryQuery: _searchCategory),
                _buildBookList(filterType: 'outOfStock', categoryQuery: _searchCategory),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.pushNamed(context, '/add');
        },
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBookList({required String filterType, required String categoryQuery}) {
    Query<Book> query = FirebaseFirestore.instance
        .collection('books')
        .withConverter<Book>(
          fromFirestore: Book.fromFirestore,
          toFirestore: (book, _) => book.toFirestore(),
        );

    // Apply Tab filter using .where()
    if (filterType == 'available') {
      query = query.where('copies', isGreaterThan: 0);
    } else if (filterType == 'outOfStock') {
      query = query.where('copies', isEqualTo: 0);
    }

    // Apply Category search filter using .where() if specified
    if (categoryQuery.isNotEmpty) {
      // Note: Firestore equality query is case-sensitive. We capitalize first letter or match exact string.
      query = query.where('category', isEqualTo: categoryQuery);
    }

    return StreamBuilder<QuerySnapshot<Book>>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Error loading books:\n${snapshot.error}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return const Center(
            child: Text(
              'No books yet',
              style: TextStyle(fontSize: 18, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
          );
        }

        return ListView.builder(
          itemCount: docs.length,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          itemBuilder: (context, index) {
            final book = docs[index].data();
            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(vertical: 6),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: book.copies > 0 ? Colors.indigo.shade100 : Colors.red.shade100,
                  child: Icon(
                    Icons.book,
                    color: book.copies > 0 ? Colors.indigo : Colors.red,
                  ),
                ),
                title: Text(
                  book.title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text('Author: ${book.author}'),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text('Category: ${book.category}'),
                        const SizedBox(width: 12),
                        Text(
                          'Copies: ${book.copies}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: book.copies > 0 ? Colors.green.shade700 : Colors.red,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                isThreeLine: true,
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailsScreen(book: book),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
