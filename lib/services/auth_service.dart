import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  /// Collection whose document IDs are the UIDs of administrators.
  ///
  /// A user is an admin if and only if `admins/{uid}` exists. Grant access by
  /// creating that document from the Firebase console — never from the client.
  /// `firestore.rules` checks the very same document, so the UI and the
  /// backend cannot drift apart.
  static const adminsCollection = 'admins';

  final _auth = FirebaseAuth.instance;

  // Resolved admin state, shared across AuthService instances so screens that
  // build one on the fly don't each pay for a Firestore read.
  static String? _resolvedForUid;
  static bool _resolvedIsAdmin = false;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Last resolved admin state for the signed-in user.
  ///
  /// Returns `false` until [loadAdminStatus] has completed — callers that need
  /// a definitive answer should await that instead.
  bool get isAdmin => _resolvedIsAdmin && _resolvedForUid == currentUser?.uid;

  /// Resolves admin status against Firestore and caches it for the session.
  ///
  /// The result is memoised per UID, so calling this from `build` is cheap
  /// after the first read. Pass [force] to re-check (e.g. right after the
  /// admin document was created).
  Future<bool> loadAdminStatus({bool force = false}) async {
    final user = currentUser;
    if (user == null) {
      _resolvedForUid = null;
      _resolvedIsAdmin = false;
      return false;
    }

    if (!force && _resolvedForUid == user.uid) return _resolvedIsAdmin;

    var result = false;
    try {
      final doc = await FirebaseFirestore.instance
          .collection(adminsCollection)
          .doc(user.uid)
          .get();
      result = doc.exists;
    } on FirebaseException {
      // Rules denied the read, or the collection does not exist yet.
      result = false;
    }

    _resolvedForUid = user.uid;
    _resolvedIsAdmin = result;
    return result;
  }

  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      _clearAdminCache();
      return null;
    } on FirebaseAuthException catch (e) {
      return _msg(e.code);
    }
  }

  Future<String?> signUp(String email, String password) async {
    try {
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      _clearAdminCache();
      return null;
    } on FirebaseAuthException catch (e) {
      return _msg(e.code);
    }
  }

  Future<void> signOut() async {
    _clearAdminCache();
    await _auth.signOut();
  }

  void _clearAdminCache() {
    _resolvedForUid = null;
    _resolvedIsAdmin = false;
  }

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
