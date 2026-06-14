import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'yonetici/app_theme.dart';
import 'yonetici/depo_ekle_tab.dart';
import 'yonetici/harita_tab.dart';
import 'yonetici/depo_listesi_tab.dart';
import 'yonetici/talepler_tab.dart';

class YoneticiScreen extends StatelessWidget {
  const YoneticiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        backgroundColor: AppColors.bgPrimary,
        appBar: AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.navyDeep,
                  AppColors.navyMid,
                  Color(0xFF1F4E79),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          title: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.safeGreen,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.safeGreen.withOpacity(0.6),
                      blurRadius: 6,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("LOJİSTİK AĞI YÖNETİMİ",
                      style: AppTextStyles.appTitle),
                  Text("YÖNETİCİ PANELİ",
                      style: AppTextStyles.appSubtitle),
                ],
              ),
            ],
          ),
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 56,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Container(
              decoration: const BoxDecoration(
                border: Border(
                    top: BorderSide(color: Color(0x22FFFFFF), width: 1)),
              ),
              child: TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF6A8FAD),
                indicatorColor: AppColors.steelAccent,
                indicatorWeight: 2.5,
                indicatorSize: TabBarIndicatorSize.label,
                labelStyle: AppTextStyles.tabLabel,
                unselectedLabelStyle: AppTextStyles.tabLabel,
                tabs: const [
                  Tab(icon: Icon(Icons.add_business_outlined, size: 18), text: "Depo Ekle"),
                  Tab(icon: Icon(Icons.map_outlined, size: 18),           text: "Harita"),
                  Tab(icon: Icon(Icons.warehouse_outlined, size: 18),     text: "Depolar"),
                  Tab(icon: Icon(Icons.notifications_outlined, size: 18), text: "Talepler"),
                ],
              ),
            ),
          ),
          actions: [
            Center(
              child: Container(
                width: 34,
                height: 34,
                margin: const EdgeInsets.only(right: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0x33FFFFFF)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: const Icon(Icons.logout_outlined,
                      color: Colors.white, size: 17),
                  onPressed: () async => await FirebaseAuth.instance.signOut(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            ),
          ],
        ),
        body: const TabBarView(
          children: [
            DepoEkleTab(),
            HaritaTab(),
            DepoListesiTab(),
            IhtiyacTalepleriTab(),
          ],
        ),
      ),
    );
  }
}
