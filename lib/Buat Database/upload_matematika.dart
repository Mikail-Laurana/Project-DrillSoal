import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UploadSoalService {
  Future<void> uploadSoalMatematika() async {
    final firestore = FirebaseFirestore.instance;

    // Load file JSON
    String data = await rootBundle.loadString("assets/matematika.json");
    final jsonData = json.decode(data);

    // Path: soal → <document> → bahasa_indonesia
    String mainDocId = jsonData["soal"].keys.first;
    final soalMap = jsonData["soal"][mainDocId]["matematika"];

    for (var key in soalMap.keys) {
      var item = soalMap[key];

      await firestore
          .collection("soal")
          .doc(mainDocId)
          .collection("matematika")
          .add({
        "pertanyaan": item["pertanyaan"],
        "opsi": item["opsi"],
        "jawaban_benar": item["jawaban_benar"],
        "pembahasan": item["pembahasan"],
        "created_at": FieldValue.serverTimestamp(),
      });
    }

    print("UPLOAD SOAL MATEMATIKA BERHASIL!");
  }
}
