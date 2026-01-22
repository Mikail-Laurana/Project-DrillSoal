import 'package:drill_soal_app/pages/bahan_belajar.dart';
import 'package:drill_soal_app/pages/drill_page.dart';
import 'package:drill_soal_app/pages/hasil_page.dart';
import 'package:drill_soal_app/pages/mapel_page.dart';
import 'package:drill_soal_app/pages/peringkat_page.dart';
import 'package:drill_soal_app/pages/register_page.dart';
import 'package:drill_soal_app/pages/riwayat_page.dart';
import 'package:drill_soal_app/upload_bahasainggris.dart';
import 'package:drill_soal_app/upload_banksoal.dart';
import 'package:drill_soal_app/upload_materi.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:intl/date_symbol_data_file.dart';
import 'Bahan_Pembelajaran/materi_detail_page.dart';
import 'Bahan_Pembelajaran/materi_page.dart';
import 'controllers/soal_controller.dart';
import 'firebase_options.dart';
import 'controllers/auth_controller.dart';
import 'migrate_banksoal.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Get.testMode = false; // biarkan default

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  

  // init controller
  Get.put(AuthController());
  Get.put(SoalController());

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => LoginPage()),
        GetPage(name: '/home', page: () => HomePage()),
        GetPage(name: '/register', page: () => RegisterPage()),
        GetPage(name: '/mapel', page: () => MapelPage()),
        GetPage(name: '/drill', page: () => DrillPage()),
        GetPage(name: "/hasil", page: () => HasilPage()),
        GetPage(name: "/riwayat", page: () => RiwayatPage(),),
        GetPage(name: "/leaderboard", page: () => LeaderboardPage(),),
        GetPage(name: "/belajar", page: () => PembelajaranPage(),),
        GetPage(name: "/materi", page: () => MateriPage(),),
      ],
    );
  }
}
