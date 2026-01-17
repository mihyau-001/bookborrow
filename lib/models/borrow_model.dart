import 'package:cloud_firestore/cloud_firestore.dart';

class BorrowModel {
  final String id;
  final String userId;
  final String userName;
  final String bookId;
  final String bookTitle;
  final String bookAuthor;
  final DateTime tanggalPinjam;
  final DateTime tanggalKembali;
  final DateTime? tanggalDikembalikan;
  final String status; // 'active', 'returned', 'overdue'
  final DateTime createdAt;

  BorrowModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.bookId,
    required this.bookTitle,
    required this.bookAuthor,
    required this.tanggalPinjam,
    required this.tanggalKembali,
    this.tanggalDikembalikan,
    required this.status,
    required this.createdAt,
  });

  // Factory dari Firestore
  factory BorrowModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return BorrowModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      bookId: data['bookId'] ?? '',
      bookTitle: data['bookTitle'] ?? '',
      bookAuthor: data['bookAuthor'] ?? '',
      tanggalPinjam: (data['tanggalPinjam'] as Timestamp).toDate(),
      tanggalKembali: (data['tanggalKembali'] as Timestamp).toDate(),
      tanggalDikembalikan: data['tanggalDikembalikan'] != null
          ? (data['tanggalDikembalikan'] as Timestamp).toDate()
          : null,
      status: data['status'] ?? 'active',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  // Convert ke Map untuk Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookAuthor': bookAuthor,
      'tanggalPinjam': Timestamp.fromDate(tanggalPinjam),
      'tanggalKembali': Timestamp.fromDate(tanggalKembali),
      'tanggalDikembalikan': tanggalDikembalikan != null
          ? Timestamp.fromDate(tanggalDikembalikan!)
          : null,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Helper: Check apakah sudah terlambat
  bool get isTerlambat {
    if (status == 'returned') return false;
    return DateTime.now().isAfter(tanggalKembali);
  }

  // Helper: Hitung sisa hari
  int get sisaHari {
    if (status == 'returned') return 0;
    final diff = tanggalKembali.difference(DateTime.now()).inDays;
    return diff < 0 ? 0 : diff;
  }

  // Helper: Hitung hari keterlambatan
  int get hariTerlambat {
    if (status == 'returned' || !isTerlambat) return 0;
    return DateTime.now().difference(tanggalKembali).inDays;
  }

  // Helper: Format tanggal Indonesia
  String formatTanggal(DateTime tanggal) {
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${tanggal.day} ${months[tanggal.month - 1]} ${tanggal.year}';
  }

  // Helper: Format tanggal dengan jam
  String formatTanggalLengkap(DateTime tanggal) {
    final months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${tanggal.day} ${months[tanggal.month - 1]} ${tanggal.year}, ${tanggal.hour.toString().padLeft(2, '0')}:${tanggal.minute.toString().padLeft(2, '0')}';
  }

  // Helper: Status color untuk UI
  String get statusColor {
    switch (status) {
      case 'active':
        return isTerlambat ? 'red' : 'green';
      case 'returned':
        return 'blue';
      case 'overdue':
        return 'red';
      default:
        return 'grey';
    }
  }

  // Helper: Status text Indonesia
  String get statusText {
    if (status == 'returned') return 'Dikembalikan';
    if (isTerlambat) return 'Terlambat';
    return 'Aktif';
  }

  // Helper: Deadline warning
  String get deadlineWarning {
    if (status == 'returned') return 'Sudah dikembalikan';
    if (isTerlambat) return 'Terlambat ${hariTerlambat} hari';
    if (sisaHari == 0) return 'Jatuh tempo hari ini!';
    if (sisaHari <= 3) return 'Sisa ${sisaHari} hari lagi';
    return 'Tenggat: ${formatTanggal(tanggalKembali)}';
  }

  // CopyWith untuk update
  BorrowModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? bookId,
    String? bookTitle,
    String? bookAuthor,
    DateTime? tanggalPinjam,
    DateTime? tanggalKembali,
    DateTime? tanggalDikembalikan,
    String? status,
    DateTime? createdAt,
  }) {
    return BorrowModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      bookId: bookId ?? this.bookId,
      bookTitle: bookTitle ?? this.bookTitle,
      bookAuthor: bookAuthor ?? this.bookAuthor,
      tanggalPinjam: tanggalPinjam ?? this.tanggalPinjam,
      tanggalKembali: tanggalKembali ?? this.tanggalKembali,
      tanggalDikembalikan: tanggalDikembalikan ?? this.tanggalDikembalikan,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'PeminjamanModel(id: $id, bookTitle: $bookTitle, status: $status, tanggalPinjam: $tanggalPinjam, tanggalKembali: $tanggalKembali)';
  }
}