import 'package:cloud_firestore/cloud_firestore.dart';

class BookModel {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final String? description;
  final String? coverUrl;
  final bool available;
  final String? borrowedBy;
  final Timestamp? borrowedAt;
  final Timestamp createdAt;
  final Timestamp? updatedAt;
  final String category;

  BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    this.description,
    this.coverUrl,
    required this.available,
    this.borrowedBy,
    this.borrowedAt,
    required this.createdAt,
    this.updatedAt,
    this.category = 'other',
  });

  factory BookModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookModel(
      id: doc.id,
      title: data['title'] ?? '',
      author: data['author'] ?? '',
      isbn: data['isbn'] ?? '',
      description: data['description'],
      coverUrl: data['coverUrl'],
      available: data['available'] ?? true,
      borrowedBy: data['borrowedBy'],
      borrowedAt: data['borrowedAt'],
      createdAt: data['createdAt'] ?? Timestamp.now(),
      updatedAt: data['updatedAt'],
      category: data['category'] ?? 'other'
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'isbn': isbn,
      'description': description,
      'coverUrl': coverUrl,
      'available': available,
      'borrowedBy': borrowedBy,
      'borrowedAt': borrowedAt,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      'category': category,
    };
  }
}