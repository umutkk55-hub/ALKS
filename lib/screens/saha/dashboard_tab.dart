import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'saha_colors.dart';
import 'saha_widgets.dart';

class DashboardTab extends StatelessWidget {
  final String currentUid;
  const DashboardTab({super.key, required this.currentUid});

  Color _aciliyetRengi(String a) {
    switch (a) {
      case 'Kritik': return SAC.alertRed;
      case 'Yüksek': return SAC.warningAmber;
      default:        return SAC.infoBlue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SahaDurumKarti(currentUid: currentUid),
        const SizedBox(height: 14),

        // İstatistik kartları
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('ihtiyac_talepleri')
              .where('sahaUid', isEqualTo: currentUid)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(
                  child: CircularProgressIndicator(color: SAC.steel));
            }
            final t = snapshot.data!.docs;
            return Column(children: [
              Row(children: [
                StatKarti(deger: t.length.toString(), etiket: "Toplam",
                    renk: SAC.steel, ikon: Icons.list_alt_outlined),
                const SizedBox(width: 10),
                StatKarti(
                    deger: t.where((x) => x['durum'] == 'Beklemede').length.toString(),
                    etiket: "Beklemede",
                    renk: SAC.warningAmber,
                    ikon: Icons.hourglass_empty_rounded),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                StatKarti(
                    deger: t.where((x) => x['durum'] == 'Karşılanıyor').length.toString(),
                    etiket: "Karşılanıyor",
                    renk: SAC.infoBlue,
                    ikon: Icons.local_shipping_outlined),
                const SizedBox(width: 10),
                StatKarti(
                    deger: t.where((x) => x['durum'] == 'Tamamlandı').length.toString(),
                    etiket: "Tamamlandı",
                    renk: SAC.safeGreen,
                    ikon: Icons.check_circle_outline),
              ]),
            ]);
          },
        ),

        const SizedBox(height: 16),
        sahaSectionLabel("Kritik & Acil Talepler",
            Icons.warning_amber_outlined, SAC.alertRed),

        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('ihtiyac_talepleri')
              .where('sahaUid', isEqualTo: currentUid)
              .where('durum', isEqualTo: 'Beklemede')
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return _buildBosKart();
            }
            final kritikler = snapshot.data!.docs
                .where((t) =>
                    t['aciliyetSeviyesi'] == 'Kritik' ||
                    t['aciliyetSeviyesi'] == 'Yüksek')
                .toList();
            if (kritikler.isEmpty) return _buildBosKart();
            return Column(
              children: kritikler.map((t) {
                final aciliyet = t['aciliyetSeviyesi'] as String;
                final renk = _aciliyetRengi(aciliyet);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: SAC.bgCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                        color: Color.fromRGBO(
                            renk.red, renk.green, renk.blue, 0.3)),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: IntrinsicHeight(
                      child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(width: 4, color: renk),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(children: [
                                  Icon(Icons.warning_amber_rounded,
                                      color: renk, size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(t['ihtiyacTuru'],
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 13,
                                                  color: SAC.txtPrimary)),
                                          Text(
                                              "${t['bolge']} · ${t['miktar']} adet",
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: SAC.txtSecond)),
                                        ]),
                                  ),
                                  SahaBadge(label: aciliyet, color: renk),
                                ]),
                              ),
                            ),
                          ]),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ]),
    );
  }

  Widget _buildBosKart() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Color.fromRGBO(39, 174, 96, 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Color.fromRGBO(39, 174, 96, 0.25)),
      ),
      child: const Row(children: [
        Icon(Icons.check_circle_outline, color: SAC.safeGreen, size: 18),
        SizedBox(width: 8),
        Text("Bekleyen kritik talep yok.",
            style: TextStyle(
                color: SAC.safeGreen,
                fontWeight: FontWeight.w600,
                fontSize: 13)),
      ]),
    );
  }
}

// ── Saha Durum Kartı ─────────────────────────────────────────────
class SahaDurumKarti extends StatefulWidget {
  final String currentUid;
  const SahaDurumKarti({super.key, required this.currentUid});

  @override
  State<SahaDurumKarti> createState() => _SahaDurumKartiState();
}

class _SahaDurumKartiState extends State<SahaDurumKarti> {
  String _secilenDurum = 'Normal';
  final _notController = TextEditingController();
  bool _yukleniyor = false;

  final List<Map<String, dynamic>> durumlar = [
    {'ad': 'Normal', 'renk': SAC.safeGreen},
    {'ad': 'Dikkat', 'renk': SAC.warningAmber},
    {'ad': 'Kritik', 'renk': Color(0xFFE67E22)},
    {'ad': 'Acil',   'renk': SAC.alertRed},
  ];

  @override
  void initState() {
    super.initState();
    _yukle();
  }

  @override
  void dispose() {
    _notController.dispose();
    super.dispose();
  }

  Future<void> _yukle() async {
    final doc = await FirebaseFirestore.instance
        .collection('saha_durumlar')
        .doc(widget.currentUid)
        .get();
    if (doc.exists && mounted) {
      setState(() {
        _secilenDurum = doc['durum'] ?? 'Normal';
        _notController.text = doc['not'] ?? '';
      });
    }
  }

  Future<void> _guncelle() async {
    setState(() => _yukleniyor = true);
    await FirebaseFirestore.instance
        .collection('saha_durumlar')
        .doc(widget.currentUid)
        .set({
      'sahaUid': widget.currentUid,
      'durum': _secilenDurum,
      'not': _notController.text.trim(),
      'guncellemeTarihi': FieldValue.serverTimestamp(),
    });
    setState(() => _yukleniyor = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Row(children: [
          Icon(Icons.check_circle_outline, color: Colors.white, size: 16),
          SizedBox(width: 8),
          Text("Saha durumu güncellendi."),
        ]),
        backgroundColor: SAC.safeGreen,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return sahaCard(children: [
      sahaSectionLabel("Saha Durumu", Icons.location_on_outlined, SAC.navyMid),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        children: durumlar.map((d) {
          final sel = _secilenDurum == d['ad'];
          final renk = d['renk'] as Color;
          return GestureDetector(
            onTap: () => setState(() => _secilenDurum = d['ad']),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: sel ? renk : SAC.bgPrimary,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                    color: sel ? renk : SAC.border,
                    width: sel ? 1.5 : 1),
              ),
              child: Text(d['ad'],
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: sel ? Colors.white : SAC.txtSecond)),
            ),
          );
        }).toList(),
      ),
      const SizedBox(height: 10),
      TextFormField(
        controller: _notController,
        maxLines: 2,
        style: const TextStyle(fontSize: 13, color: SAC.txtPrimary),
        decoration: sahaFieldDeco('Saha notu', Icons.notes_outlined),
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: SAC.navyMid,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
          icon: _yukleniyor
              ? const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2))
              : const Icon(Icons.save_outlined, size: 16),
          label: const Text("Durumu Güncelle",
              style:
                  TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          onPressed: _yukleniyor ? null : _guncelle,
        ),
      ),
    ]);
  }
}

// ── Stat Kartı ───────────────────────────────────────────────────
class StatKarti extends StatelessWidget {
  final String deger, etiket;
  final Color renk;
  final IconData ikon;
  const StatKarti({
    super.key,
    required this.deger,
    required this.etiket,
    required this.renk,
    required this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: SAC.bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color:
                  Color.fromRGBO(renk.red, renk.green, renk.blue, 0.3)),
        ),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color:
                  Color.fromRGBO(renk.red, renk.green, renk.blue, 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(ikon, color: renk, size: 18),
          ),
          const SizedBox(width: 10),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(deger,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: renk)),
            Text(etiket,
                style: const TextStyle(fontSize: 11, color: SAC.txtMuted)),
          ]),
        ]),
      ),
    );
  }
}
