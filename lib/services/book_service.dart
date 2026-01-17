import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/exceptions/app_exceptions.dart';
import '../models/book_model.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class BookService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> _checkInternetConnection() async {
    try {
      final connectivity = Connectivity();
      final connectivityResult = await connectivity.checkConnectivity();
      return connectivityResult != ConnectivityResult.none;
    } catch (_) {
      return false;
    }
  }

  Stream<List<BookModel>> getBooks() {
    try {
      return _firestore
          .collection('books')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => BookModel.fromFirestore(doc))
                .toList(),
          );
    } catch (e) {
      throw AppException('Gagal memuat data buku');
    }
  }

  Stream<List<BookModel>> getAvailableBooks() {
    try {
      return _firestore
          .collection('books')
          .where('available', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((doc) => BookModel.fromFirestore(doc))
                .toList(),
          );
    } catch (e) {
      throw AppException('Gagal memuat data buku');
    }
  }

  Future<void> addBook(Map<String, dynamic> bookData) async {
    try {
      // NETWORK CHECK DICOMMENT DULU
      // final hasConnection = await _checkInternetConnection();
      // if (!hasConnection) {
      //   throw NetworkException();
      // }

      if (bookData['title'] == null || bookData['title'].toString().isEmpty) {
        throw ValidationException('Judul buku harus diisi');
      }
      if (bookData['author'] == null || bookData['author'].toString().isEmpty) {
        throw ValidationException('Penulis harus diisi');
      }
      if (bookData['isbn'] == null || bookData['isbn'].toString().isEmpty) {
        throw ValidationException('ISBN harus diisi');
      }

      await _firestore.collection('books').add({
        ...bookData,
        'available': true,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // PRINT KALO BERHASIL
      print('🔥 BUKU BERHASIL DITAMBAH KE FIRESTORE 🔥');
    } catch (e) {
      // PRINT ERROR DETAIL BIAR TAU SALAHNYA DI MANA
      print('❌ ERROR ADD BOOK DETAIL: $e');

      if (e is AppException) rethrow;
      throw AppException('Gagal menambah buku');
    }
  }

  Future<void> updateBook(String bookId, Map<String, dynamic> bookData) async {
    try {
      final hasConnection = await _checkInternetConnection();
      if (!hasConnection) {
        throw NetworkException();
      }

      await _firestore.collection('books').doc(bookId).update({
        ...bookData,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw AppException('Gagal mengupdate buku');
    }
  }

  Future<void> deleteBook(String bookId) async {
    try {
      final hasConnection = await _checkInternetConnection();
      if (!hasConnection) {
        throw NetworkException();
      }

      final bookDoc = await _firestore.collection('books').doc(bookId).get();

      if (!bookDoc.exists) {
        throw BookNotFoundException();
      }

      final bookData = bookDoc.data();
      if (bookData?['available'] == false) {
        throw AppException('Tidak dapat menghapus buku yang sedang dipinjam');
      }

      await _firestore.collection('books').doc(bookId).delete();
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException('Gagal menghapus buku');
    }
  }
}