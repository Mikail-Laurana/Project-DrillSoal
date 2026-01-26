import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';
import 'controllers/auth_controller.dart';
import 'controllers/soal_controller.dart';

import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/register_page.dart';
import 'pages/mapel_page.dart';
import 'pages/drill_page.dart';
import 'pages/hasil_page.dart';
import 'pages/riwayat_page.dart';
import 'pages/peringkat_page.dart';
import 'pages/bahan_belajar.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,

      // 🔥 BINDING RESMI & AMAN
      initialBinding: BindingsBuilder(() {
        Get.put(AuthController(), permanent: true);
        Get.put(SoalController(), permanent: true);
      }),

      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => LoginPage()),
        GetPage(name: '/register', page: () => RegisterPage()),
        GetPage(name: '/home', page: () => HomePage()),
        GetPage(name: '/mapel', page: () => MapelPage()),
        GetPage(name: '/drill', page: () => DrillPage()),
        GetPage(name: '/hasil', page: () => HasilPage()),
        GetPage(name: '/riwayat', page: () => RiwayatPage()),
        GetPage(name: '/leaderboard', page: () => LeaderboardPage()),
        GetPage(name: '/belajar', page: () => PembelajaranPage()),
      ],
    );
  }
}
