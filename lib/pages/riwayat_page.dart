import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  // Get icon and color based on subject
  Map<String, dynamic> getMapelInfo(String mapel) {
    switch (mapel.toLowerCase()) {
      case 'bahasa indonesia':
        return {'icon': Icons.book_outlined, 'color': Colors.blue};
      case 'bahasa inggris':
        return {'icon': Icons.language_outlined, 'color': Colors.green};
      case 'matematika':
        return {'icon': Icons.calculate_outlined, 'color': Colors.orange};
      default:
        return {'icon': Icons.menu_book, 'color': Colors.grey};
    }
  }

  // Get grade info based on score
  Map<String, dynamic> getGradeInfo(int nilai) {
    if (nilai >= 80) {
      return {
        'color': Colors.green,
        'gradient': [Colors.green, Colors.green.shade300],
        'label': 'Luar Biasa',
        'icon': Icons.emoji_events,
      };
    } else if (nilai >= 60) {
      return {
        'color': Colors.blue,
        'gradient': [Colors.blue, Colors.blue.shade300],
        'label': 'Bagus',
        'icon': Icons.thumb_up,
      };
    } else if (nilai >= 40) {
      return {
        'color': Colors.orange,
        'gradient': [Colors.orange, Colors.orange.shade300],
        'label': 'Cukup',
        'icon': Icons.sentiment_satisfied,
      };
    } else {
      return {
        'color': Colors.red,
        'gradient': [Colors.red, Colors.red.shade300],
        'label': 'Perlu Belajar',
        'icon': Icons.sentiment_dissatisfied,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text("Riwayat Drill"),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.info_outline),
            onPressed: () {
              _showInfoDialog(context);
            },
            tooltip: 'Info',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(uid)
            .collection("riwayatDrill")
            .orderBy("tanggal", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text(
                    'Memuat riwayat...',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Terjadi kesalahan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Gagal memuat riwayat',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.history,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                  ),
                  SizedBox(height: 24),
                  Text(
                    "Belum ada riwayat drill",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    "Mulai latihan untuk melihat riwayat",
                    style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: Icon(Icons.arrow_back),
                    label: Text('Kembali'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          var data = snapshot.data!.docs;

          // Calculate statistics
          int totalDrill = data.length;
          int totalBenar = 0;
          int totalSalah = 0;
          double avgNilai = 0;

          for (var doc in data) {
            totalBenar += (doc["benar"] as int);
            totalSalah += (doc["salah"] as int);
            avgNilai += (doc["nilai"] as int);
          }
          avgNilai = totalDrill > 0 ? avgNilai / totalDrill : 0;

          return Column(
            children: [
              // Statistics Card
              Container(
                margin: EdgeInsets.all(16),
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).primaryColor,
                      Theme.of(context).primaryColor.withOpacity(0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Theme.of(context).primaryColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Statistik Latihan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatColumn(
                          icon: Icons.assignment,
                          label: 'Total Drill',
                          value: '$totalDrill',
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.white.withOpacity(0.3),
                        ),
                        _buildStatColumn(
                          icon: Icons.check_circle,
                          label: 'Benar',
                          value: '$totalBenar',
                        ),
                        Container(
                          width: 1,
                          height: 40,
                          color: Colors.white.withOpacity(0.3),
                        ),
                        _buildStatColumn(
                          icon: Icons.star,
                          label: 'Rata-rata',
                          value: '${avgNilai.toStringAsFixed(0)}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Filter/Sort Section (Optional - can be added later)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Riwayat Terbaru',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    Text(
                      '$totalDrill drill',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12),

              // List of History
              Expanded(
                child: ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    var item = data[index];
                    var mapel = item["mapel"] ?? "Unknown";
                    var nilai = item["nilai"] ?? 0;
                    var benar = item["benar"] ?? 0;
                    var salah = item["salah"] ?? 0;
                    var total = item["totalSoal"] ?? 0;
                    var tanggal = (item["tanggal"] as Timestamp).toDate();

                    return _buildRiwayatCard(
                      context: context,
                      mapel: mapel,
                      nilai: nilai,
                      benar: benar,
                      salah: salah,
                      total: total,
                      tanggal: tanggal,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatColumn({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 24),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildRiwayatCard({
    required BuildContext context,
    required String mapel,
    required int nilai,
    required int benar,
    required int salah,
    required int total,
    required DateTime tanggal,
  }) {
    final mapelInfo = getMapelInfo(mapel);
    final gradeInfo = getGradeInfo(nilai);
    final IconData mapelIcon = mapelInfo['icon'];
    final Color mapelColor = mapelInfo['color'];
    final Color gradeColor = gradeInfo['color'];
    final String gradeLabel = gradeInfo['label'];

    // Format tanggal
    final now = DateTime.now();
    final difference = now.difference(tanggal);
    String timeAgo;

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        timeAgo = '${difference.inMinutes} menit yang lalu';
      } else {
        timeAgo = '${difference.inHours} jam yang lalu';
      }
    } else if (difference.inDays == 1) {
      timeAgo = 'Kemarin';
    } else if (difference.inDays < 7) {
      timeAgo = '${difference.inDays} hari yang lalu';
    } else {
      timeAgo = DateFormat("dd MMM yyyy").format(tanggal);
    }

    return Container(
      margin: EdgeInsets.only(bottom: 12),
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Left Color Bar
              Container(
                width: 5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: gradeInfo['gradient'],
                  ),
                ),
              ),

              // Main Content
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Subject Icon
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: mapelColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          mapelIcon,
                          color: mapelColor,
                          size: 28,
                        ),
                      ),
                      SizedBox(width: 16),

                      // Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Subject Name & Grade
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    mapel,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: gradeColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: gradeColor.withOpacity(0.3),
                                    ),
                                  ),
                                  child: Text(
                                    gradeLabel,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: gradeColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),

                            // Stats
                            Row(
                              children: [
                                _buildMiniStat(
                                  icon: Icons.check_circle,
                                  value: '$benar',
                                  color: Colors.green,
                                ),
                                SizedBox(width: 12),
                                _buildMiniStat(
                                  icon: Icons.cancel,
                                  value: '$salah',
                                  color: Colors.red,
                                ),
                                SizedBox(width: 12),
                                _buildMiniStat(
                                  icon: Icons.quiz,
                                  value: '$total soal',
                                  color: Colors.blue,
                                ),
                              ],
                            ),
                            SizedBox(height: 8),

                            // Time
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 14,
                                  color: Colors.grey[500],
                                ),
                                SizedBox(width: 4),
                                Text(
                                  timeAgo,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Score Circle
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: gradeInfo['gradient'],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: gradeColor.withOpacity(0.3),
                              blurRadius: 8,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            "$nilai",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniStat({
    required IconData icon,
    required String value,
    required Color color,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        SizedBox(width: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
      ],
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(Icons.info, color: Colors.blue),
            SizedBox(width: 12),
            Text('Tentang Nilai'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow(Colors.green, 'Luar Biasa', '≥ 80'),
            SizedBox(height: 8),
            _buildInfoRow(Colors.blue, 'Bagus', '60 - 79'),
            SizedBox(height: 8),
            _buildInfoRow(Colors.orange, 'Cukup', '40 - 59'),
            SizedBox(height: 8),
            _buildInfoRow(Colors.red, 'Perlu Belajar', '< 40'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(Color color, String label, String range) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Text(
          range,
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
      ],
    );
  }
}