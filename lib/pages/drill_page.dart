import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/soal_controller.dart';

class DrillPage extends StatefulWidget {
  @override
  State<DrillPage> createState() => _DrillPageState();
}

class _DrillPageState extends State<DrillPage> {
  final SoalController soalC = Get.find();

  int currentIndex = 0;
  List<int?> jawabanUser = [];
  late String mapel;

  late Timer timer;
  int sisaDetik = 300; // 5 menit

  @override
  void initState() {
    super.initState();
    mapel = Get.arguments["mapel"];

    // Array jawaban user
    jawabanUser = List<int?>.filled(soalC.soalList.length, null);

    // Timer
    timer = Timer.periodic(Duration(seconds: 1), (t) {
      if (sisaDetik > 0) {
        setState(() => sisaDetik--);
      } else {
        t.cancel();
        // auto submit jika waktu habis
        _submitJawaban();
      }
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  String formatTimer(int detik) {
    int m = detik ~/ 60;
    int s = detik % 60;
    return "${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  Color getTimerColor() {
    if (sisaDetik > 120) return Colors.green;
    if (sisaDetik > 60) return Colors.orange;
    return Colors.red;
  }

  void _submitJawaban() {
    // Cek apakah semua soal sudah dijawab
    int belumDijawab = jawabanUser.where((j) => j == null).length;

    if (belumDijawab > 0) {
      Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
              SizedBox(width: 12),
              Text('Konfirmasi Submit'),
            ],
          ),
          content: Text(
            'Anda masih memiliki $belumDijawab soal yang belum dijawab.\n\nApakah Anda yakin ingin submit?',
            style: TextStyle(fontSize: 15),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Get.back();
                timer.cancel();
                Get.offNamed("/hasil", arguments: {
                  "soal": soalC.soalList,
                  "jawabanUser": jawabanUser,
                  "mapel": mapel,     // <= KIRIM KE HASIL PAGE
                });

              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              child: Text('Ya, Submit'),
            ),
          ],
        ),
      );
    } else {
      timer.cancel();
      Get.offNamed("/hasil", arguments: {
        "soal": soalC.soalList,
        "jawabanUser": jawabanUser,
        "mapel": mapel,     // <= KIRIM KE HASIL PAGE
      });

    }
  }

  void _showNavigationSheet() {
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
              'Navigasi Soal',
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
                itemCount: soalC.soalList.length,
                itemBuilder: (context, index) {
                  bool isAnswered = jawabanUser[index] != null;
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
                            : isAnswered
                            ? Colors.green
                            : Colors.grey[200],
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
                            color: (isCurrent || isAnswered)
                                ? Colors.white
                                : Colors.grey[700],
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
                _buildLegend(Colors.green, 'Dijawab'),
                _buildLegend(Colors.grey[200]!, 'Belum', textColor: Colors.grey[700]!),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String label, {Color textColor = Colors.white}) {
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
    return Obx(() {
      if (soalC.soalList.isEmpty) {
        return Scaffold(
          backgroundColor: Colors.grey[50],
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  "Memuat soal...",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        );
      }

      if (currentIndex >= soalC.soalList.length) {
        currentIndex = 0;
      }

      var soal = soalC.soalList[currentIndex];
      int soalTerjawab = jawabanUser.where((j) => j != null).length;
      double progress = soalTerjawab / soalC.soalList.length;

      return WillPopScope(
        onWillPop: () async {
          final shouldExit = await showDialog<bool>(
            context: context,
            barrierDismissible: false,
            builder: (BuildContext dialogContext) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: Text('Keluar dari Drill?'),
                content: Text('Progress Anda akan hilang. Yakin ingin keluar?'),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop(false);
                    },
                    child: Text('Batal'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop(true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: Text('Ya, Keluar'),
                  ),
                ],
              );
            },
          ) ?? false;

          // Cancel timer dan clear controller jika user memilih keluar
          if (shouldExit) {
            timer.cancel();
            // Clear soal list agar tidak ada konflik
            soalC.soalList.clear();
            // Langsung ke home page
            Get.offAllNamed("/home");
            return false; // Prevent default pop
          }

          return false; // Don't pop if cancel
        },
        child: Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Soal ${currentIndex + 1} dari ${soalC.soalList.length}',
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 4),
                Text(
                  '$soalTerjawab soal terjawab',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
                ),
              ],
            ),
            actions: [
              // Timer
              Container(
                margin: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: getTimerColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: getTimerColor(),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      color: getTimerColor(),
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Text(
                      formatTimer(sisaDetik),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: getTimerColor(),
                      ),
                    ),
                  ],
                ),
              ),

              // Navigation Button
              IconButton(
                icon: Icon(Icons.grid_view_rounded),
                onPressed: _showNavigationSheet,
                tooltip: 'Navigasi Soal',
              ),
            ],
          ),
          body: Column(
            children: [
              // Progress Bar
              Container(
                height: 4,
                child: LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                            Row(
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Pertanyaan',
                                    style: TextStyle(
                                      color: Colors.blue[700],
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 16),
                            Text(
                              soal["pertanyaan"],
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
                      SizedBox(height: 24),

                      // Options Label
                      Text(
                        'Pilih Jawaban:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[700],
                        ),
                      ),
                      SizedBox(height: 12),

                      // Answer Options
                      ...List.generate(soal["opsi"].length, (i) {
                        bool isSelected = jawabanUser[currentIndex] == i;
                        String optionLabel = String.fromCharCode(65 + i); // A, B, C, D

                        return Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.blue
                                    : Colors.grey[300]!,
                                width: isSelected ? 2 : 1,
                              ),
                              boxShadow: isSelected
                                  ? [
                                BoxShadow(
                                  color: Colors.blue.withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ]
                                  : [],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    jawabanUser[currentIndex] = i;
                                  });
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Row(
                                    children: [
                                      // Option Letter
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: isSelected
                                              ? Colors.blue
                                              : Colors.grey[100],
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Center(
                                          child: Text(
                                            optionLabel,
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: isSelected
                                                  ? Colors.white
                                                  : Colors.grey[700],
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 16),

                                      // Option Text
                                      Expanded(
                                        child: Text(
                                          soal["opsi"][i],
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.grey[800],
                                            fontWeight: isSelected
                                                ? FontWeight.w600
                                                : FontWeight.normal,
                                          ),
                                        ),
                                      ),

                                      // Check Icon
                                      if (isSelected)
                                        Icon(
                                          Icons.check_circle,
                                          color: Colors.blue,
                                          size: 24,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                      SizedBox(height: 24),
                    ],
                  ),
                ),
              ),

              // Bottom Navigation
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

                    // Next/Submit Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (currentIndex < soalC.soalList.length - 1) {
                            setState(() => currentIndex++);
                          } else {
                            _submitJawaban();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: currentIndex == soalC.soalList.length - 1
                              ? Colors.green
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              currentIndex == soalC.soalList.length - 1
                                  ? "Submit"
                                  : "Selanjutnya",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              currentIndex == soalC.soalList.length - 1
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
    });
  }
}