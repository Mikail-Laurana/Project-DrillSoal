import 'package:flutter/material.dart';
import 'materi_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MapelMateri extends StatelessWidget {
  const MapelMateri({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Pilih Mata Pelajaran")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("mapel")
            .orderBy("urutan")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final mapelList = snapshot.data!.docs;

          return ListView.builder(
            itemCount: mapelList.length,
            itemBuilder: (context, index) {
              final data = mapelList[index];

              return ListTile(
                title: Text(data["nama"]),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MateriPage(
                        mapelId: data.id,        // ✅ indo / inggris / matematika
                        mapelNama: data["nama"],
                      ),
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

