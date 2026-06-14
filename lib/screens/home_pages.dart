import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'relief_agency_screen.dart';
import 'depo_sorumlusu_screen.dart';
import 'yonetici_screen.dart';
import 'saha_sorumlusu_screen.dart';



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
              // Çıkış yapınca otomatik olarak auth_screen'e dönecek
            },
          )
        ],
      ),
      body: body,
    );
  }
}

class YoneticiHome extends StatelessWidget {
  const YoneticiHome({super.key});
  @override
  Widget build(BuildContext context) {
    return const YoneticiScreen();
  }
}


class DepoSorumlusuHome extends StatelessWidget {
  const DepoSorumlusuHome({super.key});
  @override
  Widget build(BuildContext context) {
    return const DepoSorumlusuScreen(); 
  }
}

class SahaSorumlusuHome extends StatelessWidget {
  const SahaSorumlusuHome({super.key});
  @override
  Widget build(BuildContext context) {
    return const SahaSorumlusuScreen(); 
  }
}


class YardimKurulusuHome extends StatelessWidget {
  const YardimKurulusuHome({super.key});
  @override
  Widget build(BuildContext context) {
    return const ReliefAgencyScreen(); 
  }
}