import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LearningPage extends StatelessWidget {
  LearningPage({super.key});

  // Link YouTube per mapel
  final Map<String, String> mapelLinks = {
    "Bahasa Indonesia": "https://www.youtube.com/watch?v=ZkoCtbiLbSI",
    "Bahasa Inggris": "https://www.youtube.com/watch?v=ZkoCtbiLbSI",
    "Matematika": "https://www.youtube.com/watch?v=ZkoCtbiLbSI",
  };

  // Fungsi membuka YouTube
  Future<void> openYoutube(String url) async {
    final Uri uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      print("Tidak bisa membuka link");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pembelajaran"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Pilih Mata Pelajaran",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            /// List MAPEL
            Expanded(
              child: ListView(
                children: mapelLinks.entries.map((item) {
                  return Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(16),
                      title: Text(
                        item.key,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      trailing: const Icon(Icons.play_circle_fill, size: 30),
                      onTap: () {
                        openYoutube(item.value);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
