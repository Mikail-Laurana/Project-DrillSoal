import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MateriDetailPage extends StatelessWidget {
  final QueryDocumentSnapshot data;
  const MateriDetailPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(data["judul"])),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              data["deskripsi"],
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            Text("Tipe Konten: ${data["kontenType"]}"),
            const SizedBox(height: 10),
            Text("URL: ${data["kontenUrl"]}"),
          ],
        ),
      ),
    );
  }
}
