import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BankSoalUploader {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Future<void> uploadBankSoalFromJson() async {
    try {
      // Load file JSON
      final String jsonString =
      await rootBundle.loadString('assets/banksoal.json');
      final Map<String, dynamic> data = json.decode(jsonString);

      // Loop tiap mapel
      for (var mapel in data.keys) {
        await firestore.collection('banksoal').doc(mapel).set(
          data[mapel],
        );
      }

      print("✅ Bank soal berhasil diupload");
    } catch (e) {
      print("❌ ERROR upload bank soal: $e");
    }
  }
}
