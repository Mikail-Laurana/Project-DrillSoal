import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'materi_detail_page.dart';

class MateriPage extends StatelessWidget {
  const MateriPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Materi Pembelajaran")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("materi")
            .where("aktif", isEqualTo: true)
            .orderBy("urutan")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final materiList = snapshot.data!.docs;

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
