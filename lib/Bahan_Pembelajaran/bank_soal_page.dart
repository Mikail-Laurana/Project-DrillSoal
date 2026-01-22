import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drill_soal_app/Bahan_Pembelajaran/soal_page.dart';
import 'package:flutter/material.dart';

class BankSoalPage extends StatelessWidget {
  const BankSoalPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Bank Soal")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("banksoal") // ✅ FIX
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Bank soal masih kosong"));
          }

          final mapelList = snapshot.data!.docs;

          return ListView.builder(
            itemCount: mapelList.length,
            itemBuilder: (context, index) {
              final mapelId = mapelList[index].id;

              return ListTile(
                leading: const Icon(Icons.quiz),
                title: Text(mapelId),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SoalPage(mapelId: mapelId),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

