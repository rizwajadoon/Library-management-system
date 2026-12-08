import 'package:cloud_firestore/cloud_firestore.dart';

class Book {
  final String title;
  final String author;
  final String isbn;
  final String category;
  final int copies;
  final int year;
  final DateTime? addedOn;
  final DateTime? updatedOn;

  Book({
    required this.title,
    required this.author,
    required this.isbn,
    required this.category,
    required this.copies,
    required this.year,
    this.addedOn,
    this.updatedOn,
  });

  // Factory constructor to create a Book from a Firestore DocumentSnapshot
  factory Book.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
    SnapshotOptions? options,
  ) {
    final data = snapshot.data();
    return Book(
      title: data?['title'] ?? '',
      author: data?['author'] ?? '',
      isbn: data?['isbn'] ?? snapshot.id,
      category: data?['category'] ?? 'General',
      copies: data?['copies'] ?? 0,
      year: data?['year'] ?? 2000,
      addedOn: (data?['addedOn'] as Timestamp?)?.toDate(),
      updatedOn: (data?['updatedOn'] as Timestamp?)?.toDate(),
    );
  }

  // Method to convert Book to a Map for Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'author': author,
      'isbn': isbn,
      'category': category,
      'copies': copies,
      'year': year,
      if (addedOn != null) 'addedOn': addedOn,
      if (updatedOn != null) 'updatedOn': updatedOn,
    };
  }

  // CopyWith method for immutability and local updates
  Book copyWith({
    String? title,
    String? author,
    String? isbn,
    String? category,
    int? copies,
    int? year,
    DateTime? addedOn,
    DateTime? updatedOn,
  }) {
    return Book(
      title: title ?? this.title,
      author: author ?? this.author,
      isbn: isbn ?? this.isbn,
      category: category ?? this.category,
      copies: copies ?? this.copies,
      year: year ?? this.year,
      addedOn: addedOn ?? this.addedOn,
      updatedOn: updatedOn ?? this.updatedOn,
    );
  }
}
