import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UploadMateriService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> uploadMateri() async {
    try {
      // 🔹 load file JSON dari assets
      final String data =
      await rootBundle.loadString("assets/materi.json");

      final Map<String, dynamic> jsonData = json.decode(data);
      final Map<String, dynamic> materiMap = jsonData["materi"];


      // 🔹 loop setiap materi
      for (final entry in materiMap.entries) {
        final String docId = entry.key;
        final Map<String, dynamic> item = entry.value;

        await firestore.collection("materi").doc(docId).set({
          "mapelId": item["mapelId"],
          "judul": item["judul"],
          "deskripsi": item["deskripsi"],
          "kontenType": item["kontenType"],
          "kontenUrl": item["kontenUrl"],
          "expReward": item["expReward"],
          "urutan": item["urutan"],
          "aktif": item["aktif"],
          "created_at": FieldValue.serverTimestamp(),
        });
      }


      print("✅ UPLOAD MATERI BERHASIL");
    } catch (e) {
      print("❌ ERROR UPLOAD MATERI: $e");
    }
  }
}
