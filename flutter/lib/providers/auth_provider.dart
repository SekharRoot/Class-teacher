import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/firebase_config.dart';
import '../models/user_profile.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseConfig.firestore;

  User? _currentUser;
  UserProfile? _userProfile;
  String _activeSchoolId = 'default_school';
  String _activeSchoolName = 'Default School';
  bool _isLoading = true;

  User? get currentUser => _currentUser;
  UserProfile? get userProfile => _userProfile;
  String get activeSchoolId => _activeSchoolId;
  String get activeSchoolName => _activeSchoolName;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;

  AuthProvider() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  Future<void> _onAuthStateChanged(User? user) async {
    _currentUser = user;
    if (user != null) {
      await fetchUserProfile(user.uid);
    } else {
      _userProfile = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUserProfile(String uid) async {
    _isLoading = true;
    notifyListeners();
    try {
      final docSnap = await _db.collection('users').doc(uid).get();
      if (docSnap.exists && docSnap.data() != null) {
        _userProfile = UserProfile.fromMap(uid, docSnap.data()!);
        _activeSchoolId = _userProfile!.schoolId;
        _activeSchoolName = _userProfile!.schoolName;
      }
    } catch (e) {
      print('[AuthProvider] fetchUserProfile error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      if (cred.user != null) {
        await fetchUserProfile(cred.user!.uid);
        return true;
      }
      return false;
    } catch (e) {
      print('[AuthProvider] signIn error: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _currentUser = null;
    _userProfile = null;
    notifyListeners();
  }

  void setActiveSchool(String schoolId, String schoolName) {
    _activeSchoolId = schoolId;
    _activeSchoolName = schoolName;
    notifyListeners();
  }
}
