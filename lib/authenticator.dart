import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/account.dart';

class Authenticator {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ---------------- REGISTER ----------------
  Future<Account?> registerUser({
    required String email,
    required String password,
    required String name,
    UserRole role = UserRole.guest, // default role
  }) async {
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      Account account = Account(
        id: userCredential.user!.uid,
        name: name,
        email: email,
        password: password, // ⚠️ in real apps, don’t store plain password
        role: role,
      );

      await _firestore.collection("Accounts").doc(account.id).set(account.toMap());

      return account;
    } on FirebaseAuthException catch (e) {
      throw e;
    }
  }

  // ---------------- LOGIN ----------------
  Future<Account?> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      DocumentSnapshot userDoc =
          await _firestore.collection("Accounts").doc(userCredential.user!.uid).get();

      if (userDoc.exists) {
        return Account.fromMap(userDoc.data() as Map<String, dynamic>);
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw e;
    }
  }

  // ---------------- LOGOUT ----------------
  Future<void> logout() async {
    await _auth.signOut();
  }

  // ---------------- CURRENT USER ----------------
  Future<Account?> getCurrentAccount() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    DocumentSnapshot userDoc =
        await _firestore.collection("Accounts").doc(user.uid).get();

    if (userDoc.exists) {
      return Account.fromMap(userDoc.data() as Map<String, dynamic>);
    }
    return null;
  }
}
