import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/favorite_model.dart';

class FavoriteProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<String> _favoriteBookIds = [];

  List<String> get favoriteBookIds => _favoriteBookIds;

  // Load favorite IDs untuk cek status
  Future<void> loadFavorites(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('favorites')
          .where('userId', isEqualTo: userId)
          .get();

      _favoriteBookIds = snapshot.docs
          .map((doc) => doc.data()['bookId'] as String)
          .toList();
      notifyListeners();
    } catch (e) {
      print('❌ Error loading favorites: $e');
    }
  }

  // Stream favorites
  Stream<List<FavoriteModel>> getUserFavorites(String userId) {
    return _firestore
        .collection('favorites')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => FavoriteModel.fromFirestore(doc))
              .toList();
        });
  }

  // Check if book is favorited
  bool isFavorite(String bookId) {
    return _favoriteBookIds.contains(bookId);
  }

  // Toggle favorite
  Future<void> toggleFavorite({
    required String userId,
    required String bookId,
    required String bookTitle,
    required String bookAuthor,
    required String bookIsbn,
  }) async {
    try {
      final isFav = isFavorite(bookId);

      if (isFav) {
        // Remove from favorites
        final snapshot = await _firestore
            .collection('favorites')
            .where('userId', isEqualTo: userId)
            .where('bookId', isEqualTo: bookId)
            .get();

        for (var doc in snapshot.docs) {
          await doc.reference.delete();
        }

        _favoriteBookIds.remove(bookId);
        print('✅ Removed from favorites');
      } else {
        // Add to favorites
        await _firestore.collection('favorites').add({
          'userId': userId,
          'bookId': bookId,
          'bookTitle': bookTitle,
          'bookAuthor': bookAuthor,
          'bookIsbn': bookIsbn,
          'createdAt': FieldValue.serverTimestamp(),
        });

        _favoriteBookIds.add(bookId);
        print('✅ Added to favorites');
      }

      notifyListeners();
    } catch (e) {
      print('❌ Error toggling favorite: $e');
      rethrow;
    }
  }

  // Get favorite count
  Future<int> getFavoriteCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('favorites')
          .where('userId', isEqualTo: userId)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error getting favorite count: $e');
      return 0;
    }
  }
}