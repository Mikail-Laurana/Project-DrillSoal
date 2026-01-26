import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drill_soal_app/Bahan_Pembelajaran/mapel_materi.dart';
import 'package:drill_soal_app/Bahan_Pembelajaran/progress_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../Bahan_Pembelajaran/bank_soal_page.dart';
import '../Bahan_Pembelajaran/materi_page.dart';

class PembelajaranPage extends StatefulWidget {
  const PembelajaranPage({super.key});

  @override
  State<PembelajaranPage> createState() => _PembelajaranPageState();
}

class _PembelajaranPageState extends State<PembelajaranPage> {

  int level = 1;
  int exp = 0;
  int poin = 0;
  String? profilePicUrl;
  bool isLoading = false;
  String? profilePic;

  final List<String> avatarList = [
    "assets/profile/avatar1.jpeg",
    "assets/profile/avatar2.jpeg",
    "assets/profile/avatar3.jpg",
    "assets/profile/avatar4.jpg",
  ];

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .get();

    final data = doc.data() ?? {};

    setState(() {
      level = data["level"] ?? 1;
      exp = data["exp"] ?? 0;
      poin = data["poin"] ?? 0;
      profilePic =
          data["profilePic"] ?? "assets/profile/avatar1.jpeg";
    });
  }


  Future<void> selectAvatar(String avatarPath) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .update({
      "profilePic": avatarPath,
    });

    setState(() {
      profilePic = avatarPath;
    });

    Navigator.pop(context);
  }

  void showAvatarPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.builder(
            shrinkWrap: true,
            itemCount: avatarList.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (_, index) {
              return GestureDetector(
                onTap: () => selectAvatar(avatarList[index]),
                child: CircleAvatar(
                  backgroundImage: AssetImage(avatarList[index]),
                  radius: 40,
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Halaman Pembelajaran"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),

          GestureDetector(
            onTap: showAvatarPicker,
            child: CircleAvatar(
              radius: 55,
              backgroundColor: Colors.grey[300],
              backgroundImage:
              profilePic != null ? AssetImage(profilePic!) : null,
              child: profilePic == null
                  ? const Icon(Icons.person, size: 60, color: Colors.white)
                  : null,
            ),
          ),

          const SizedBox(height: 10),
          const Text(
            "Ketuk foto untuk mengganti profil",
            style: TextStyle(fontSize: 13, color: Colors.grey),
          ),

          const SizedBox(height: 25),

          Expanded(
            child: ListView(
              children: [
                buildMenuTile(
                  title: "Materi Pembelajaran",
                  icon: Icons.menu_book,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MapelMateri()),
                    );
                  },
                ),

                buildMenuTile(
                  title: "Bank Soal",
                  icon: Icons.quiz,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const BankSoalPage()),
                    );
                  },
                ),

                buildMenuTile(
                  title: "Progress Belajar",
                  icon: Icons.bar_chart,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProgressPage()),
                    );
                  },
                ),

              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMenuTile({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, size: 30),
      title: Text(title, style: const TextStyle(fontSize: 18)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }
}
