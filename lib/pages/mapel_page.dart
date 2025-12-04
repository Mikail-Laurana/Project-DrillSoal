import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/soal_controller.dart';

class MapelPage extends StatelessWidget {
  final SoalController soalC = Get.find();

  final List<Map<String, dynamic>> mapelList = [
    {
      "id": "bahasa_indonesia",
      "name": "Bahasa Indonesia",
      "icon": Icons.book_outlined,
      "color": Colors.blue,
    },
    {
      "id": "bahasa_inggris",
      "name": "Bahasa Inggris",
      "icon": Icons.language_outlined,
      "color": Colors.green,
    },
    {
      "id": "matematika",
      "name": "Matematika",
      "icon": Icons.calculate_outlined,
      "color": Colors.orange,
    },
  ];

  @override
  Widget build(BuildContext context) {

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    });

    void pilihJumlahSoal(String mapel, String mapelName) {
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle Bar
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 24),

              // Title
              Text(
                'Pilih Jumlah Soal',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                mapelName,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 24),

              // 5 Soal Option
              _buildSoalOption(
                context: context,
                jumlah: 5,
                estimasi: '~5 menit',
                icon: Icons.flash_on,
                color: Colors.blue,
                onTap: () async {
                  Get.back();
                  _showLoadingDialog(context);
                  try {
                    // Clear soal sebelumnya
                    soalC.soalList.clear();
                    await soalC.loadSoal(mapel, jumlahSoal: 5);
                    Get.back(); // close loading
                    Get.toNamed("/drill", arguments: {
                      "mapel": mapel,
                    });
                  } catch (e) {
                    Get.back(); // close loading if error
                    Get.snackbar(
                      'Error',
                      'Gagal memuat soal: $e',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                  }
                },
              ),
              SizedBox(height: 12),

              // 10 Soal Option
              _buildSoalOption(
                context: context,
                jumlah: 10,
                estimasi: '~10 menit',
                icon: Icons.workspace_premium,
                color: Colors.orange,
                onTap: () async {
                  Get.back();
                  _showLoadingDialog(context);
                  try {
                    // Clear soal sebelumnya
                    soalC.soalList.clear();
                    await soalC.loadSoal(mapel, jumlahSoal: 10);
                    Get.back(); // close loading
                    Get.toNamed("/drill", arguments: {
                      "mapel": mapel,
                    });
                  } catch (e) {
                    Get.back(); // close loading if error
                    Get.snackbar(
                      'Error',
                      'Gagal memuat soal: $e',
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: Colors.red,
                      colorText: Colors.white,
                    );
                  }
                },
              ),
              SizedBox(height: 16),

              // Cancel Button
              TextButton(
                onPressed: () => Get.back(),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(
                  'Batal',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        ),
        isScrollControlled: true,
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text('Pilih Mata Pelajaran'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Section
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.05),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilih mata pelajaran',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Mulai latihan soal sesuai pilihan Anda',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Mapel List
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.all(20),
              itemCount: mapelList.length,
              separatorBuilder: (context, index) => SizedBox(height: 12),
              itemBuilder: (context, i) {
                final mapel = mapelList[i];
                return _buildMapelCard(
                  context: context,
                  id: mapel['id'],
                  name: mapel['name'],
                  icon: mapel['icon'],
                  color: mapel['color'],
                  onTap: () => pilihJumlahSoal(mapel['id'], mapel['name']),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapelCard({
    required BuildContext context,
    required String id,
    required String name,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Row(
              children: [
                // Icon Container
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 32,
                  ),
                ),
                SizedBox(width: 16),

                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Latihan soal $name',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),

                // Arrow Icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios,
                    color: color,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSoalOption({
    required BuildContext context,
    required int jumlah,
    required String estimasi,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    icon,
                    color: color,
                    size: 28,
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$jumlah Soal',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 16,
                            color: Colors.grey[600],
                          ),
                          SizedBox(width: 4),
                          Text(
                            estimasi,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: color,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLoadingDialog(BuildContext context) {
    Get.dialog(
      WillPopScope(
        onWillPop: () async => false,
        child: Center(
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
                Text(
                  'Memuat soal...',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }
}