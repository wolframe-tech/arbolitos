import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static Future<User?> signInOrRegister({
    required String email,
    required String password,
    required bool isLogin,
  }) async {
    if (isLogin) {
      final res =
          await _auth.signInWithEmailAndPassword(email: email, password: password);
      return res.user;
    } else {
      final res = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      return res.user;
    }
  }

  // 🌿 New: Google Sign-In
  static Future<User?> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return null; // user canceled
    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);
    return userCredential.user;
  }

  static Future<void> signOut() async {
    await _auth.signOut();
    await GoogleSignIn().signOut();
  }
}
