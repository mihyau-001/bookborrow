import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/exceptions/app_exceptions.dart';
import '../models/borrow_model.dart';

class PeminjamanProvider {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream untuk ambil peminjaman user
  Stream<List<BorrowModel>> getUserPeminjaman(String userId) {
    try {
      return _firestore
          .collection('peminjaman')
          .where('userId', isEqualTo: userId)
          .snapshots()
          .map((snapshot) {
            final docs = snapshot.docs
                .map((doc) => BorrowModel.fromFirestore(doc))
                .toList();
            docs.sort((a, b) => b.tanggalPinjam.compareTo(a.tanggalPinjam));
            return docs;
          })
          .handleError((error) {
            print('❌ Error getUserPeminjaman: $error');
            return <BorrowModel>[];
          });
    } catch (e) {
      print('❌ Error getUserPeminjaman: $e');
      return Stream.value([]);
    }
  }

  // Stream untuk ambil semua peminjaman (admin)
  Stream<List<BorrowModel>> getAllPeminjaman() {
    try {
      return _firestore
          .collection('peminjaman')
          .snapshots()
          .map((snapshot) {
            final docs = snapshot.docs
                .map((doc) => BorrowModel.fromFirestore(doc))
                .toList();
            docs.sort((a, b) => b.tanggalPinjam.compareTo(a.tanggalPinjam));
            return docs;
          })
          .handleError((error) {
            print('❌ Error getAllPeminjaman: $error');
            return <BorrowModel>[];
          });
    } catch (e) {
      print('❌ Error getAllPeminjaman: $e');
      return Stream.value([]);
    }
  }

  // Pinjam buku
  Future<void> pinjamBuku({
    required String userId,
    required String userName,
    required String bookId,
  }) async {
    try {
      final bookDoc = await _firestore.collection('books').doc(bookId).get();

      if (!bookDoc.exists) {
        throw BookNotFoundException();
      }

      final bookData = bookDoc.data();
      if (bookData == null) {
        throw BookNotFoundException();
      }

      if (bookData['available'] != true) {
        throw BookNotAvailableException();
      }

      // Cek batas peminjaman (maks 3 buku)
      final userPeminjaman = await _firestore
          .collection('peminjaman')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'active')
          .get();

      if (userPeminjaman.docs.length >= 3) {
        throw BorrowLimitException();
      }

      final batch = _firestore.batch();

      // Update buku jadi tidak tersedia
      batch.update(_firestore.collection('books').doc(bookId), {
        'available': false,
        'borrowedBy': userId,
        'borrowedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Buat record peminjaman
      final peminjamanRef = _firestore.collection('peminjaman').doc();
      final now = Timestamp.now();

      batch.set(peminjamanRef, {
        'id': peminjamanRef.id,
        'userId': userId,
        'userName': userName,
        'bookId': bookId,
        'bookTitle': bookData['title'] ?? 'Unknown',
        'bookAuthor': bookData['author'] ?? 'Unknown',
        'tanggalPinjam': now,
        'tanggalKembali': Timestamp.fromDate(
          DateTime.now().add(const Duration(days: 14)),
        ),
        'status': 'active',
        'createdAt': now,
      });

      await batch.commit();
      print('✅ Buku berhasil dipinjam: ${bookData['title']}');
    } catch (e) {
      print('❌ Gagal meminjam buku: $e');
      if (e is AppException) rethrow;
      throw AppException('Gagal meminjam buku: ${e.toString()}');
    }
  }

  // Kembalikan buku
  Future<void> kembalikanBuku(String peminjamanId, String bookId) async {
    try {
      final batch = _firestore.batch();

      // Update buku jadi tersedia
      batch.update(_firestore.collection('books').doc(bookId), {
        'available': true,
        'borrowedBy': null,
        'borrowedAt': null,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Update status peminjaman
      final now = Timestamp.now();
      batch.update(_firestore.collection('peminjaman').doc(peminjamanId), {
        'status': 'returned',
        'tanggalDikembalikan': now,
      });

      await batch.commit();
      print('✅ Buku berhasil dikembalikan');
    } catch (e) {
      print('❌ Gagal mengembalikan buku: $e');
      throw AppException('Gagal mengembalikan buku: ${e.toString()}');
    }
  }

  // Method untuk get active peminjaman count
  Future<int> getJumlahPeminjamanAktif(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('peminjaman')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: 'active')
          .get();

      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error getJumlahPeminjamanAktif: $e');
      return 0;
    }
  }

  // Method untuk check apakah buku sedang dipinjam user
  Future<bool> isBukuDipinjamUser(String userId, String bookId) async {
    try {
      final snapshot = await _firestore
          .collection('peminjaman')
          .where('userId', isEqualTo: userId)
          .where('bookId', isEqualTo: bookId)
          .where('status', isEqualTo: 'active')
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('❌ Error isBukuDipinjamUser: $e');
      return false;
    }
  }
}