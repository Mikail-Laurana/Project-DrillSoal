import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HasilPage extends StatefulWidget {
  @override
  State<HasilPage> createState() => _HasilPageState();
}

class _HasilPageState extends State<HasilPage> {
  int currentIndex = 0;
  bool isPoinAdded = false;

  Future<void> simpanRiwayat({
    required String mapel,
    required int benar,
    required int salah,
    required int totalSoal,
    required int nilai,
  }) async {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(uid)
        .collection("riwayatDrill")
        .add({
      "mapel": mapel,
      "benar": benar,
      "salah": salah,
      "totalSoal": totalSoal,
      "nilai": nilai,
      "tanggal": Timestamp.now(),
    });

    print("Riwayat drill berhasil disimpan.");
  }

  Future<void> tambahPoin(int benar) async {
    if (isPoinAdded) return; // Prevent double addition

    int tambah = benar * 20;
    String uid = FirebaseAuth.instance.currentUser!.uid;

    DocumentReference userRef =
    FirebaseFirestore.instance.collection("users").doc(uid);

    await FirebaseFirestore.instance.runTransaction((transaction) async {
      DocumentSnapshot snapshot = await transaction.get(userRef);
      if (!snapshot.exists) return;

      int poinLama = snapshot["poin"] ?? 0;
      int poinBaru = poinLama + tambah;

      transaction.update(userRef, {"poin": poinBaru});
    });

    setState(() {
      isPoinAdded = true;
    });
  }

  void _showNavigationSheet(List soal, List jawabanUser) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle Bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 16),

            Text(
              'Navigasi Pembahasan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),

            // Grid Nomor Soal
            Container(
              constraints: BoxConstraints(maxHeight: 300),
              child: GridView.builder(
                shrinkWrap: true,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 1,
                ),
                itemCount: soal.length,
                itemBuilder: (context, index) {
                  int? jawab = jawabanUser[index];
                  int kunci = soal[index]["jawaban_benar"];
                  bool isCorrect = jawab != null && jawab == kunci;
                  bool isCurrent = index == currentIndex;

                  return InkWell(
                    onTap: () {
                      setState(() => currentIndex = index);
                      Get.back();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? Colors.blue
                            : isCorrect
                            ? Colors.green
                            : Colors.red,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isCurrent
                              ? Colors.blue[700]!
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 16),

            // Legend
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildLegend(Colors.blue, 'Aktif'),
                _buildLegend(Colors.green, 'Benar'),
                _buildLegend(Colors.red, 'Salah'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[700]),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments ?? {};
    final soal = args["soal"] ?? [];
    final jawabanUser = args["jawabanUser"] ?? [];

    if (soal.isEmpty || jawabanUser.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text("Error")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 80, color: Colors.red),
              SizedBox(height: 16),
              Text(
                "Data hasil tidak ditemukan.",
                style: TextStyle(fontSize: 18),
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Get.offAllNamed('/home'),
                child: Text('Kembali ke Home'),
              ),
            ],
          ),
        ),
      );
    }

    // Hitung nilai
    int benar = 0;
    for (int i = 0; i < soal.length; i++) {
      int? jawab = jawabanUser[i];
      int kunci = soal[i]["jawaban_benar"];
      if (jawab != null && jawab == kunci) benar++;
    }

    int salah = soal.length - benar;
    int nilai = ((benar / soal.length) * 100).round();
    int poinDapat = benar * 20;

    var s = soal[currentIndex];
    int? userAnswer = jawabanUser[currentIndex];
    int kunci = s["jawaban_benar"];
    bool currentIsCorrect = userAnswer != null && userAnswer == kunci;

    // Determine grade and color
    Color gradeColor;
    String gradeText;
    IconData gradeIcon;

    if (nilai >= 80) {
      gradeColor = Colors.green;
      gradeText = "Luar Biasa!";
      gradeIcon = Icons.emoji_events;
    } else if (nilai >= 60) {
      gradeColor = Colors.blue;
      gradeText = "Bagus!";
      gradeIcon = Icons.thumb_up;
    } else if (nilai >= 40) {
      gradeColor = Colors.orange;
      gradeText = "Cukup Baik";
      gradeIcon = Icons.sentiment_satisfied;
    } else {
      gradeColor = Colors.red;
      gradeText = "Perlu Belajar Lagi";
      gradeIcon = Icons.sentiment_dissatisfied;
    }

    return WillPopScope(
      onWillPop: () async {
        Get.offAllNamed('/home');
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.close),
            onPressed: () => Get.offAllNamed('/home'),
          ),
          title: Text('Pembahasan ${currentIndex + 1} dari ${soal.length}'),
          actions: [
            IconButton(
              icon: Icon(Icons.grid_view_rounded),
              onPressed: () => _showNavigationSheet(soal, jawabanUser),
              tooltip: 'Navigasi Soal',
            ),
          ],
        ),
        body: Column(
          children: [
            // ============================
            //    BAGIAN ATAS (SCORE CARD)
            // ============================
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    gradeColor,
                    gradeColor.withOpacity(0.7),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: gradeColor.withOpacity(0.3),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Icon & Grade Text
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(gradeIcon, color: Colors.white, size: 32),
                      SizedBox(width: 12),
                      Text(
                        gradeText,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),

                  // Score Circle
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$nilai',
                            style: TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: gradeColor,
                            ),
                          ),
                          Text(
                            'Nilai',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 20),

                  // Stats Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatItem(
                        icon: Icons.check_circle,
                        label: 'Benar',
                        value: '$benar',
                        color: Colors.white,
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      _buildStatItem(
                        icon: Icons.cancel,
                        label: 'Salah',
                        value: '$salah',
                        color: Colors.white,
                      ),
                      Container(
                        width: 1,
                        height: 40,
                        color: Colors.white.withOpacity(0.3),
                      ),
                      _buildStatItem(
                        icon: Icons.stars,
                        label: 'Poin',
                        value: '+$poinDapat',
                        color: Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Progress Indicator
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (currentIndex + 1) / soal.length,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(gradeColor),
                      minHeight: 6,
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    '${currentIndex + 1}/${soal.length}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),

            // ====================================================
            //     AREA PEMBAHASAN DENGAN ANIMASI
            // ====================================================
            Expanded(
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: 300),
                transitionBuilder: (Widget child, Animation<double> anim) {
                  return FadeTransition(
                    opacity: anim,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: Offset(0.1, 0),
                        end: Offset.zero,
                      ).animate(anim),
                      child: child,
                    ),
                  );
                },
                child: SingleChildScrollView(
                  key: ValueKey(currentIndex),
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Badge
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: currentIsCorrect
                                  ? Colors.green[50]
                                  : Colors.red[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: currentIsCorrect
                                    ? Colors.green
                                    : Colors.red,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  currentIsCorrect
                                      ? Icons.check_circle
                                      : Icons.cancel,
                                  color: currentIsCorrect
                                      ? Colors.green
                                      : Colors.red,
                                  size: 18,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  currentIsCorrect ? 'Jawaban Benar' : 'Jawaban Salah',
                                  style: TextStyle(
                                    color: currentIsCorrect
                                        ? Colors.green[700]
                                        : Colors.red[700],
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),

                      // Question Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pertanyaan',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600],
                                letterSpacing: 1,
                              ),
                            ),
                            SizedBox(height: 12),
                            Text(
                              s["pertanyaan"],
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Colors.grey[800],
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),

                      /// Opsi pilihan
                      ...List.generate(s["opsi"].length, (i) {
                        bool isSelected = userAnswer == i;
                        bool isCorrect = kunci == i;
                        String optionLabel = String.fromCharCode(65 + i);

                        Color borderColor = Colors.grey[300]!;
                        Color bgColor = Colors.white;
                        IconData? icon;
                        Color? iconColor;

                        if (isCorrect) {
                          borderColor = Colors.green;
                          bgColor = Colors.green[50]!;
                          icon = Icons.check_circle;
                          iconColor = Colors.green;
                        }
                        if (isSelected && !isCorrect) {
                          borderColor = Colors.red;
                          bgColor = Colors.red[50]!;
                          icon = Icons.cancel;
                          iconColor = Colors.red;
                        }

                        return Container(
                          margin: EdgeInsets.only(bottom: 12),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: borderColor,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              // Option Letter
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: isCorrect || (isSelected && !isCorrect)
                                      ? borderColor.withOpacity(0.2)
                                      : Colors.grey[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    optionLabel,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isCorrect || (isSelected && !isCorrect)
                                          ? borderColor
                                          : Colors.grey[700],
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(width: 16),

                              // Option Text
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s["opsi"][i],
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey[800],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    if (isSelected)
                                      Padding(
                                        padding: EdgeInsets.only(top: 4),
                                        child: Text(
                                          'Jawaban Anda',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: iconColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              // Icon
                              if (icon != null)
                                Icon(icon, color: iconColor, size: 28),
                            ],
                          ),
                        );
                      }),

                      SizedBox(height: 20),

                      /// Pembahasan
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.amber[50]!,
                              Colors.orange[50]!,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.amber[200]!,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.lightbulb,
                                  color: Colors.amber[700],
                                  size: 24,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Pembahasan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.amber[900],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            Text(
                              s["pembahasan"],
                              style: TextStyle(
                                fontSize: 15,
                                color: Colors.grey[800],
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),

            // ============================
            //      NAVIGASI BAWAH
            // ============================
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Previous Button
                  if (currentIndex > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => currentIndex--);
                        },
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(color: Colors.grey[300]!),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.arrow_back, size: 18),
                            SizedBox(width: 8),
                            Text(
                              "Sebelumnya",
                              style: TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (currentIndex > 0) SizedBox(width: 12),

                  // Next/Finish Button
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        if (currentIndex < soal.length - 1) {
                          setState(() => currentIndex++);
                        } else {
                          // Show loading
                          Get.dialog(
                            Center(
                              child: Container(
                                padding: EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(),
                                    SizedBox(height: 16),
                                    Text('Menyimpan poin & riwayat...'),
                                  ],
                                ),
                              ),
                            ),
                            barrierDismissible: false,
                          );

                          // Tambahkan poin
                          await tambahPoin(benar);

                          // Simpan riwayat pengerjaan
                          await simpanRiwayat(
                            mapel: args["mapel"],        // mapel dikirim dari DrillPage
                            benar: benar,
                            salah: soal.length - benar,
                            totalSoal: soal.length,
                            nilai: ((benar / soal.length) * 100).round(),
                          );

                          Get.back(); // Close loading
                          Get.offAllNamed('/home');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        backgroundColor: currentIndex == soal.length - 1
                            ? Colors.green
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            currentIndex == soal.length - 1
                                ? "Selesai"
                                : "Selanjutnya",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            currentIndex == soal.length - 1
                                ? Icons.check
                                : Icons.arrow_forward,
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: color.withOpacity(0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}