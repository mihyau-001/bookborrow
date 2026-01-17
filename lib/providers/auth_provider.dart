import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _user;
  UserModel? _userModel;
  bool _isLoading = true;
  bool _initialized = false;

  User? get user => _user;
  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading || !_initialized;
  bool get isAdmin => _userModel?.role == 'admin';

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    try {
      _authService.authStateChanges.listen(_onAuthStateChanged);

      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        await _loadUserData(currentUser.uid);
      }
    } catch (e) {
      debugPrint('❌ AuthProvider init error: $e');
    } finally {
      _initialized = true;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _onAuthStateChanged(User? user) async {
    _user = user;
    if (user != null) {
      await _loadUserData(user.uid);
    } else {
      _userModel = null;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadUserData(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        _userModel = UserModel.fromFirestore(doc);
        debugPrint(
          '✅ User data loaded: ${_userModel?.name} (${_userModel?.role})',
        );
      } else {
        _userModel = UserModel(
          id: userId,
          email: _user?.email ?? '',
          name: _user?.displayName ?? 'User',
          role: 'student',
          createdAt: Timestamp.now(),
        );

        await _firestore
            .collection('users')
            .doc(userId)
            .set(_userModel!.toMap());

        debugPrint('✅ New user created: ${_userModel?.name}');
      }
    } catch (e) {
      debugPrint('❌ Error loading user data: $e');
      _userModel = UserModel(
        id: userId,
        email: _user?.email ?? '',
        name: _user?.displayName ?? 'User',
        role: 'student',
        createdAt: Timestamp.now(),
      );
    }
    notifyListeners();
  }

  Future<void> signIn(String email, String password) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _authService.signIn(email, password);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();
      await _authService.signUp(email: email, password: password, name: name);
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      _isLoading = true;
      notifyListeners();
      await _authService.signOut();
      _user = null;
      _userModel = null;
    } catch (e) {
      debugPrint('❌ Sign out error: $e');
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 🔥 METHOD BARU: PROMOSI USER JADI ADMIN
  Future<void> promoteToAdmin(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'role': 'admin',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Reload data kalau user yang dipromosi adalah user yang sedang login
      if (userId == _user?.uid) {
        await _loadUserData(userId);
      }

      debugPrint('✅ User $userId promoted to admin');
    } catch (e) {
      debugPrint('❌ Error promoting user: $e');
      rethrow;
    }
  }

  // 🔥 METHOD BARU: DEMOTE ADMIN JADI STUDENT
  Future<void> demoteToStudent(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'role': 'student',
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (userId == _user?.uid) {
        await _loadUserData(userId);
      }

      debugPrint('✅ User $userId demoted to student');
    } catch (e) {
      debugPrint('❌ Error demoting user: $e');
      rethrow;
    }
  }

  Future<void> checkAuthState() async {
    if (!_initialized) {
      await _init();
    }
  }
}