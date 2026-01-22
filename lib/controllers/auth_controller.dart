import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthController extends GetxController {
  static AuthController get to => Get.find();

  FirebaseAuth auth = FirebaseAuth.instance;
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  Rx<User?> user = Rx<User?>(null);

  @override
  void onInit() {
    user.bindStream(auth.authStateChanges());
    ever(user, _moveToPage);
    super.onInit();
  }

  void _snack(String title, String msg) {
    Future.delayed(Duration.zero, () {
      if (Get.isOverlaysOpen != null) {
        Get.snackbar(title, msg);
      } else {
        // fallback agar tidak error
        print("Snackbar skipped (overlay belum siap): $title - $msg");
      }
    });
  }

  void _moveToPage(User? user) {
    Future.delayed(Duration(milliseconds: 50), () {
      if (!Get.isRegistered<AuthController>()) return;

      if (user == null) {
        Get.offAllNamed('/login');
      } else {
        Get.offAllNamed('/home');
      }
    });
  }


  Future<void> login(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        _snack("Error", "Email dan password tidak boleh kosong!");
        return;
      }

      await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      _snack("Berhasil", "Login berhasil");
    } catch (e) {
      _snack("Login Gagal", e.toString());
    }
  }

  Future<void> register(String email, String password, String username) async {
    try {
      if (email.isEmpty || password.isEmpty || username.isEmpty) {
        _snack("Error", "Semua field wajib diisi!");
        return;
      }

      if (password.length < 6) {
        _snack("Error", "Password minimal 6 karakter");
        return;
      }

      // 1️⃣ Buat akun auth
      UserCredential userCredential =
      await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      String uid = userCredential.user!.uid;

      // 2️⃣ Buat dokumen user lengkap
      await firestore.collection("users").doc(uid).set({
        "uid": uid,
        "email": email,
        "username": username,

        // avatar default dari asset
        "profilePic": "assets/profile/avatar1.jpeg",

        // sistem poin & exp
        "poin": 0,
        "level": 1,
        "exp": 0,
        "nextLevelExp": 100,

        // progress ringkas
        "materiSelesai": 0,
        "soalDikerjakan": 0,

        "created_at": FieldValue.serverTimestamp(),
      });

      // 3️⃣ Buat subcollection riwayat (opsional tapi bagus)
      await firestore
          .collection("users")
          .doc(uid)
          .collection("riwayatDrill")
          .add({
        "init": true,
        "created_at": FieldValue.serverTimestamp(),
      });

      _snack("Berhasil", "Akun berhasil dibuat!");
      Get.offAllNamed("/home");
    } catch (e) {
      _snack("Error", e.toString());
    }
  }




  Future<DocumentSnapshot> getUserProfile() async {
    String uid = auth.currentUser!.uid;
    return await firestore.collection("users").doc(uid).get();
  }

  Future<void> logout() async {
    await auth.signOut();
  }
}
