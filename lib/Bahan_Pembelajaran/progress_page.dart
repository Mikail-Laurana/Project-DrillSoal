import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final userRef =
    FirebaseFirestore.instance.collection("users").doc(uid);

    final progressRef = userRef.collection("progress");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Progress Saya"),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: userRef.snapshots(),
        builder: (context, userSnapshot) {
          if (!userSnapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final userData =
          userSnapshot.data!.data() as Map<String, dynamic>;

          final level = userData["level"];
          final exp = userData["exp"];
          final nextExp = userData["nextLevelExp"];
          final poin = userData["poin"];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// ===== LEVEL CARD =====
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Level $level",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: exp / nextExp,
                          minHeight: 10,
                        ),
                        const SizedBox(height: 8),
                        Text("EXP: $exp / $nextExp"),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// ===== POIN =====
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.star, color: Colors.orange),
                    title: const Text("Total Poin"),
                    trailing: Text(
                      poin.toString(),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// ===== PROGRESS MATERI =====
                StreamBuilder<DocumentSnapshot>(
                  stream: progressRef.doc("materi").snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();

                    final data =
                    snapshot.data!.data() as Map<String, dynamic>;

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.menu_book),
                        title: const Text("Materi Diselesaikan"),
                        trailing: Text(
                          data["totalSelesai"].toString(),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                /// ===== PROGRESS BANK SOAL =====
                StreamBuilder<DocumentSnapshot>(
                  stream: progressRef.doc("banksoal").snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return const SizedBox();

                    final data =
                    snapshot.data!.data() as Map<String, dynamic>;

                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.quiz),
                        title: const Text("Soal Dikerjakan"),
                        trailing: Text(
                          data["totalDikerjakan"].toString(),
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
