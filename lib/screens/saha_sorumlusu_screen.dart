import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'saha/saha_colors.dart';
import 'saha/dashboard_tab.dart';
import 'saha/ihtiyac_bildir_tab.dart';
import 'saha/taleplerim_tab.dart';

class SahaSorumlusuScreen extends StatefulWidget {
  const SahaSorumlusuScreen({super.key});

  @override
  State<SahaSorumlusuScreen> createState() => _SahaSorumlusuScreenState();
}

class _SahaSorumlusuScreenState extends State<SahaSorumlusuScreen> {
  final String currentUid = FirebaseAuth.instance.currentUser!.uid;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: SAC.bgPrimary,
        appBar: AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [SAC.navyDeep, SAC.navyMid, Color(0xFF1F4E79)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          title: Row(children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: SAC.safeGreen,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: Color.fromRGBO(39, 174, 96, 0.6),
                      blurRadius: 6,
                      spreadRadius: 2),
                ],
              ),
            ),
            const SizedBox(width: 10),
            const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("SAHA KOORDİNASYON",
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.4)),
                  Text("SAHA SORUMLUSU PANELİ",
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF9DB8D0),
                          letterSpacing: 1.0)),
                ]),
          ]),
          backgroundColor: Colors.transparent,
          elevation: 0,
          toolbarHeight: 56,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(52),
            child: Container(
              decoration: const BoxDecoration(
                  border:
                      Border(top: BorderSide(color: Color(0x22FFFFFF)))),
              child: TabBar(
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF6A8FAD),
                indicatorColor: SAC.steel,
                indicatorWeight: 2.5,
                indicatorSize: TabBarIndicatorSize.label,
                labelStyle: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600),
                unselectedLabelStyle: const TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w600),
                tabs: const [
                  Tab(
                      icon: Icon(Icons.dashboard_outlined, size: 17),
                      text: "Özet"),
                  Tab(
                      icon: Icon(Icons.add_alert_outlined, size: 17),
                      text: "İhtiyaç Bildir"),
                  Tab(
                      icon: Icon(Icons.list_alt_outlined, size: 17),
                      text: "Taleplerim"),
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
                    border:
                        Border.all(color: const Color(0x33FFFFFF)),
                    borderRadius: BorderRadius.circular(8)),
                child: IconButton(
                  icon: const Icon(Icons.logout_outlined,
                      color: Colors.white, size: 17),
                  onPressed: () async =>
                      await FirebaseAuth.instance.signOut(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),
            ),
          ],
        ),
        body: TabBarView(
          children: [
            DashboardTab(currentUid: currentUid),
            IhtiyacBildirTab(currentUid: currentUid),
            TaleplerimTab(currentUid: currentUid),
          ],
        ),
      ),
    );
  }
}
