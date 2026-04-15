import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => _auth.currentUser != null;

  Future<UserCredential> signUpWithEmail(String email, String password) =>
    _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<UserCredential> signInWithEmail(String email, String password) =>
    _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> resetPassword(String email) =>
    _auth.sendPasswordResetEmail(email: email);

  Future<void> signOut() => _auth.signOut();
}
