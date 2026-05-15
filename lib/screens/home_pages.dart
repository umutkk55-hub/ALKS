import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'relief_agency_screen.dart';
import 'depo_sorumlusu_screen.dart';
import 'yonetici_screen.dart';
import 'saha_sorumlusu_screen.dart';


// Ortak bir AppBar ve Çıkış Yap butonu içeren temel yapı
class BaseHomePage extends StatelessWidget {
  final String title;
  final Widget body;

  const BaseHomePage({super.key, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              // Çıkış yapınca otomatik olarak auth_screen'e dönecek (main.dart sayesinde)
            },
          )
        ],
      ),
      body: body,
    );
  }
}

// 1. Yönetici Ekranı
class YoneticiHome extends StatelessWidget {
  const YoneticiHome({super.key});
  @override
  Widget build(BuildContext context) {
    return const YoneticiScreen(); // Artık gerçek panelimiz açılacak
  }
}

// 2. Depo Sorumlusu Ekranı
class DepoSorumlusuHome extends StatelessWidget {
  const DepoSorumlusuHome({super.key});
  @override
  Widget build(BuildContext context) {
    return const DepoSorumlusuScreen(); // Gerçek depo ekranına bağlıyoruz
  }
}

// 3. Saha Sorumlusu Ekranı
class SahaSorumlusuHome extends StatelessWidget {
  const SahaSorumlusuHome({super.key});
  @override
  Widget build(BuildContext context) {
    return const SahaSorumlusuScreen(); // bunu değiştir
  }
}

// 4. Yardım Kuruluşu Ekranı
class YardimKurulusuHome extends StatelessWidget {
  const YardimKurulusuHome({super.key});
  @override
  Widget build(BuildContext context) {
    return const ReliefAgencyScreen(); // Artık o boş yazı yerine gerçek ekranımız açılacak
  }
}