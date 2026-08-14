import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static const adminEmail = 'asilbek120808@gmail.com'; // ← поменяй на свой

  final _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  bool get isAdmin => currentUser?.email == adminEmail;

  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _msg(e.code);
    }
  }

  Future<String?> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return _msg(e.code);
    }
  }

  Future<void> signOut() => _auth.signOut();

  String _msg(String code) {
    switch (code) {
      case 'user-not-found':      return 'User not found';
      case 'wrong-password':      return 'Wrong password';
      case 'email-already-in-use': return 'Email already in use';
      case 'weak-password':       return 'Password too weak (min 6 chars)';
      case 'invalid-email':       return 'Invalid email';
      default:                    return 'Something went wrong';
    }
  }
}