import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';


class SoalPage extends StatefulWidget {
  final String mapelId;
  const SoalPage({super.key, required this.mapelId});

  @override
  State<SoalPage> createState() => _SoalPageState();
}

class _SoalPageState extends State<SoalPage> {
  int indexSoal = 0;
  String? jawabanDipilih;
  bool? isBenar;
  int skor = 0;

  void cekJawaban(String jawabanUser, String jawabanBenar) {
    setState(() {
      jawabanDipilih = jawabanUser;
      isBenar = jawabanUser == jawabanBenar;
      if (isBenar!) skor += 10;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Soal ${widget.mapelId}")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("banksoal")
            .doc(widget.mapelId)
            .collection("soal")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          /// 🔹 URUTKAN SOAL BERDASARKAN ID
          final soalList = snapshot.data!.docs
            ..sort((a, b) => int.parse(a.id).compareTo(int.parse(b.id)));

          final soal = soalList[indexSoal];
          final List<String> pilihan =
          List<String>.from(soal["pilihan"]);

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Soal ${indexSoal + 1}/${soalList.length}",
                    style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 10),

                Text(
                  soal["pertanyaan"],
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 20),

                /// 🔹 OPSI JAWABAN
                ...List.generate(pilihan.length, (i) {
                  final opsiText = pilihan[i];
                  final dipilih = jawabanDipilih == opsiText;

                  Color warna = Colors.black;
                  if (jawabanDipilih != null) {
                    if (opsiText == soal["jawaban"]) {
                      warna = Colors.green;
                    } else if (dipilih) {
                      warna = Colors.red;
                    }
                  }

                  return ListTile(
                    title: Text(opsiText,
                        style: TextStyle(color: warna)),
                    leading: Icon(
                      dipilih
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: warna,
                    ),
                    onTap: jawabanDipilih == null
                        ? () => cekJawaban(
                        opsiText, soal["jawaban"])
                        : null,
                  );
                }),

                if (isBenar != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      isBenar!
                          ? "✅ Jawaban Benar"
                          : "❌ Jawaban Salah",
                      style: TextStyle(
                        fontSize: 18,
                        color: isBenar!
                            ? Colors.green
                            : Colors.red,
                      ),
                    ),
                  ),

                const Spacer(),

                /// 🔹 BUTTON NEXT / SELESAI
                ElevatedButton(
                  onPressed: jawabanDipilih == null
                      ? null
                      : () {
                    setState(() {
                      jawabanDipilih = null;
                      isBenar = null;

                      if (indexSoal <
                          soalList.length - 1) {
                        indexSoal++;
                      } else {
                        Navigator.pop(context, skor);
                      }
                    });
                  },
                  child: Text(
                    indexSoal == soalList.length - 1
                        ? "Selesai"
                        : "Soal Berikutnya",
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
