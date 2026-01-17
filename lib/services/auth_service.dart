import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../core/exceptions/app_exceptions.dart';
import '../core/utils/error_handler.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Internet check yang lebih lenient - return true kalau gagal check
  Future<bool> _checkInternetConnection() async {
    try {
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      // Kalau gagal check, anggap aja ada internet (biar gak stuck)
      return true;
    }
  }

  Future<UserCredential> signIn(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        throw ValidationException('Email dan password harus diisi');
      }

      // Check internet tapi gak blocking
      final hasConnection = await _checkInternetConnection();
      if (!hasConnection) {
        throw NetworkException();
      }

      return await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw AuthException(ErrorHandler.getErrorMessage(e), code: e.code);
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getErrorMessage(e));
    }
  }

  Future<UserCredential> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      if (email.isEmpty || password.isEmpty || name.isEmpty) {
        throw ValidationException('Semua field harus diisi');
      }

      if (password.length < 6) {
        throw ValidationException('Password minimal 6 karakter');
      }

      // Check internet tapi gak blocking
      final hasConnection = await _checkInternetConnection();
      if (!hasConnection) {
        throw NetworkException();
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      await _firestore.collection('users').doc(credential.user!.uid).set({
        'name': name,
        'email': email.trim(),
        'role': 'student',
        'createdAt': FieldValue.serverTimestamp(),
      });

      return credential;
    } on FirebaseAuthException catch (e) {
      throw AuthException(ErrorHandler.getErrorMessage(e), code: e.code);
    } catch (e) {
      if (e is AppException) rethrow;
      throw AppException(ErrorHandler.getErrorMessage(e));
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      throw AppException(ErrorHandler.getErrorMessage(e));
    }
  }
}