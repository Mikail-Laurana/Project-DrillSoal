import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class SoalController extends GetxController {
  RxList<Map<String, dynamic>> soalList = <Map<String, dynamic>>[].obs;
  RxBool isLoading = false.obs;   // ← tambahan penting

  /// Reset soal (dipanggil saat masuk ke MapelPage atau keluar dari DrillPage)
  void resetSoal() {
    soalList.clear();
    isLoading.value = false;
  }

  /// Load soal dari Firestore
  Future<void> loadSoal(String mapel, {int jumlahSoal = 10}) async {
    resetSoal();          // ← pastikan soal lama dibersihkan
    isLoading.value = true;

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection("soal")
          .doc("8WC1dhSxOFYHcl2WFgqN")
          .collection(mapel)
          .get();

      List<Map<String, dynamic>> temp = [];

      for (var doc in snapshot.docs) {
        var data = doc.data() as Map<String, dynamic>;

        temp.add({
          "pertanyaan": data["pertanyaan"],
          "opsi": List<String>.from(data["opsi"]),
          "jawaban_benar": data["jawaban_benar"],
          "pembahasan": data["pembahasan"],
        });
      }

      temp.shuffle();

      soalList.value = temp.take(jumlahSoal).toList();

      print("TOTAL SOAL DIAMBIL: ${soalList.length}");
    } catch (e) {
      print("Error load soal: $e");
    } finally {
      isLoading.value = false;   // ← supaya DrillPage tahu bahwa soal sudah selesai load
    }
  }
}
