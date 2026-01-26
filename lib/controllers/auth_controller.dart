import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find();

  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Rx<User?> user = Rx<User?>(null);

  @override
  void onInit() {
    super.onInit();

    user.bindStream(auth.authStateChanges());

    // ⚠️ JANGAN snackbar di sini
    ever<User?>(user, (u) {
      if (u == null) {
        Get.offAllNamed('/login');
      } else {
        Get.offAllNamed('/home');
      }
    });
  }

  // ❌ HAPUS snackbar internal dari auth listener
  void _snack(String title, String msg) {
    if (!Get.isRegistered<GetMaterialController>()) return;

    Get.snackbar(
      title,
      msg,
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  Future<void> login(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        _snack("Error", "Email dan password tidak boleh kosong");
        return;
      }

      await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // ✅ Snackbar AMAN karena dipanggil dari UI event
      Future.delayed(const Duration(milliseconds: 300), () {
        _snack("Berhasil", "Login berhasil");
      });
    } catch (e) {
      _snack("Login gagal", e.toString());
    }
  }

  Future<void> register(String email, String password, String username) async {
    try {
      UserCredential userCredential =
      await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final uid = userCredential.user!.uid;

      await firestore.collection("users").doc(uid).set({
        "uid": uid,
        "email": email,
        "username": username,
        "profilePic": "assets/profile/avatar1.jpeg",
        "level": 1,
        "exp": 0,
        "nextLevelExp": 100,
        "poin": 0,
        "materiSelesai": 0,
        "soalDikerjakan": 0,
        "created_at": FieldValue.serverTimestamp(),
      });

      Future.delayed(const Duration(milliseconds: 300), () {
        _snack("Berhasil", "Akun berhasil dibuat");
      });
    } catch (e) {
      _snack("Register gagal", e.toString());
    }
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> getUserProfile() async {
    final uid = auth.currentUser!.uid;
    return firestore.collection("users").doc(uid).get();
  }

  Future<void> logout() async {
    await auth.signOut();
  }
}
