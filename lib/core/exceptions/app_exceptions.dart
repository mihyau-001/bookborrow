class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException([String? message])
    : super(message ?? 'Tidak ada koneksi internet');
}

class AuthException extends AppException {
  AuthException(super.message, {super.code});
}

class FirestoreException extends AppException {
  FirestoreException(super.message, {super.code, super.originalError});
}

class ValidationException extends AppException {
  ValidationException(super.message);
}

class BookNotFoundException extends AppException {
  BookNotFoundException() : super('Buku tidak ditemukan');
}

class BookNotAvailableException extends AppException {
  BookNotAvailableException() : super('Buku sedang dipinjam');
}

class BorrowLimitException extends AppException {
  BorrowLimitException()
    : super('Anda sudah mencapai batas peminjaman (max 3 buku)');
}