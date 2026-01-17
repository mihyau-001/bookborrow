import 'package:flutter/material.dart';
import '../exceptions/app_exceptions.dart';

class ErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is AppException) {
      return error.message;
    }

    final errorString = error.toString().toLowerCase();

    // Firebase Auth Errors
    if (errorString.contains('user-not-found')) return 'Email tidak terdaftar';
    if (errorString.contains('wrong-password')) return 'Password salah';
    if (errorString.contains('email-already-in-use')) {
      return 'Email sudah digunakan';
    }
    if (errorString.contains('weak-password')) {
      return 'Password terlalu lemah (min. 6 karakter)';
    }
    if (errorString.contains('invalid-email')) {
      return 'Format email tidak valid';
    }
    if (errorString.contains('network-request-failed')) {
      return 'Tidak ada koneksi internet';
    }
    if (errorString.contains('permission-denied')) {
      return 'Anda tidak memiliki akses';
    }
    if (errorString.contains('not-found')) return 'Data tidak ditemukan';
    if (errorString.contains('already-exists')) return 'Data sudah ada';

    return 'Terjadi kesalahan. Silakan coba lagi';
  }

  static void showError(BuildContext context, dynamic error) {
    final message = getErrorMessage(error);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Color(0xFFE74C3C),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  static void showSuccess(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Color(0xFF2ECC71),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}