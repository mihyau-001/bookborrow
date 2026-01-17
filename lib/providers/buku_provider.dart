import 'package:flutter/material.dart';
import '../services/book_service.dart';
import '../models/book_model.dart';

class BukuProvider with ChangeNotifier {
  final BookService _bookService = BookService();
  List<BookModel> _books = [];
  bool _isLoading = false;

  List<BookModel> get books => _books;
  bool get isLoading => _isLoading;

  // ✅ FIX: Filter buku yang available
  List<BookModel> get availableBooks {
    return _books.where((book) => book.available).toList();
  }

  // Load books
  Future<void> loadBooks() async {
    _isLoading = true;
    notifyListeners();

    try {
      print('🔵 Loading books...');
      _books = await _bookService.getBooks().first;
      print('✅ Books loaded: ${_books.length}');
    } catch (e) {
      print('❌ Error loading books: $e');
      _books = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add book
  Future<void> addBook(Map<String, dynamic> bookData) async {
    try {
      print('🔵 Adding book...');
      await _bookService.addBook(bookData);
      print('✅ Book added, refreshing list...');
      await loadBooks(); // Refresh list
    } catch (e) {
      print('❌ Error adding book: $e');
      rethrow;
    }
  }

  // Update book
  Future<void> updateBook(String bookId, Map<String, dynamic> bookData) async {
    try {
      await _bookService.updateBook(bookId, bookData);
      await loadBooks();
    } catch (e) {
      rethrow;
    }
  }

  // Delete book
  Future<void> deleteBook(String bookId) async {
    try {
      await _bookService.deleteBook(bookId);
      await loadBooks();
    } catch (e) {
      rethrow;
    }
  }
}