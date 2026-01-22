import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MigrateBankSoalService {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> migrate() async {
    try {
      // 1️⃣ load json
      final String data =
      await rootBundle.loadString("assets/banksoal.json");

      final Map<String, dynamic> jsonData = json.decode(data);

      // 2️⃣ loop mapel (matematika, bahasa_inggris, dll)
      for (final mapelEntry in jsonData.entries) {
        final String mapelId = mapelEntry.key;
        final Map<String, dynamic> soalMap =
        mapelEntry.value["soal"];

        print("⏳ Upload soal mapel: $mapelId");

        // 3️⃣ pastikan document mapel ada
        await firestore
            .collection("banksoal")
            .doc(mapelId)
            .set({
          "mapelId": mapelId,
          "created_at": FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));

        // 4️⃣ loop soal
        for (final soalEntry in soalMap.entries) {
          final String soalId = soalEntry.key;
          final Map<String, dynamic> soalData = soalEntry.value;

          await firestore
              .collection("banksoal")
              .doc(mapelId)
              .collection("soal")
              .doc(soalId)
              .set({
            "pertanyaan": soalData["pertanyaan"],
            "pilihan": soalData["pilihan"],
            "jawaban": soalData["jawaban"],
            "created_at": FieldValue.serverTimestamp(),
          });
        }

        print("✅ Selesai mapel: $mapelId");
      }

      print("🎉 MIGRASI BANK SOAL SELESAI!");
    } catch (e) {
      print("❌ ERROR MIGRASI: $e");
    }
  }
}
