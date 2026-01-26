import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'materi_detail_page.dart';

class MateriPage extends StatelessWidget {
  final String mapelId;
  final String mapelNama;

  const MateriPage({
    super.key,
    required this.mapelId,
    required this.mapelNama,
  });

  @override
  Widget build(BuildContext context) {
    print("MASUK MATERI PAGE: $mapelId"); // ✅ DEBUG

    return Scaffold(
      appBar: AppBar(title: Text("Materi $mapelNama")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("materi")
            .where("aktif", isEqualTo: true)
            .where("mapelId", isEqualTo: mapelId)
            .orderBy("urutan")
            .snapshots(),
        builder: (context, snapshot) {

          // ✅ HANDLE ERROR
          if (snapshot.hasError) {
            return Center(
              child: Text("Error: ${snapshot.error}"),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final materiList = snapshot.data!.docs;

          if (materiList.isEmpty) {
            return const Center(
              child: Text("Belum ada materi untuk mapel ini"),
            );
          }

          return ListView.builder(
            itemCount: materiList.length,
            itemBuilder: (context, index) {
              final data = materiList[index];

              return Card(
                margin: const EdgeInsets.all(12),
                child: ListTile(
                  title: Text(data["judul"]),
                  subtitle: Text(data["deskripsi"]),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MateriDetailPage(data: data),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
