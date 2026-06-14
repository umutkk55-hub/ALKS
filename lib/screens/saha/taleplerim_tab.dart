import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'saha_colors.dart';
import 'saha_widgets.dart';

class TaleplerimTab extends StatelessWidget {
  final String currentUid;
  const TaleplerimTab({super.key, required this.currentUid});

  Color _durumRengi(String d) {
    switch (d) {
      case 'Tamamlandı':   return SAC.safeGreen;
      case 'Karşılanıyor': return SAC.infoBlue;
      case 'Beklemede':    return SAC.warningAmber;
      default:              return SAC.txtMuted;
    }
  }

  IconData _durumIkonu(String d) {
    switch (d) {
      case 'Tamamlandı':   return Icons.check_circle_rounded;
      case 'Karşılanıyor': return Icons.local_shipping_outlined;
      case 'Beklemede':    return Icons.hourglass_empty_rounded;
      default:              return Icons.help_outline;
    }
  }

  Color _aciliyetRengi(String a) {
    switch (a) {
      case 'Kritik': return SAC.alertRed;
      case 'Yüksek': return SAC.warningAmber;
      case 'Orta':   return SAC.infoBlue;
      default:        return SAC.safeGreen;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('ihtiyac_talepleri')
          .where('sahaUid', isEqualTo: currentUid)
          .orderBy('bildirimTarihi', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: SAC.steel));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                        color: SAC.bgCard,
                        shape: BoxShape.circle,
                        border: Border.all(color: SAC.border)),
                    child: const Icon(Icons.list_alt_outlined,
                        size: 40, color: SAC.txtMuted),
                  ),
                  const SizedBox(height: 14),
                  const Text("Henüz ihtiyaç talebi bildirmediniz.",
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: SAC.txtPrimary)),
                ]),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, i) {
            final talep = snapshot.data!.docs[i];
            final durum = talep['durum'] as String;
            final aciliyet = talep['aciliyetSeviyesi'] as String;
            final aciliyetRenk = _aciliyetRengi(aciliyet);
            final durumRenk = _durumRengi(durum);

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: SAC.bgCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SAC.border),
                boxShadow: [
                  BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2)),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: IntrinsicHeight(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(width: 4, color: aciliyetRenk),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    Expanded(
                                      child: Text(talep['ihtiyacTuru'],
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 15,
                                              color: SAC.txtPrimary)),
                                    ),
                                    SahaBadge(
                                        label: aciliyet,
                                        color: aciliyetRenk),
                                  ]),
                                  const SizedBox(height: 6),
                                  Row(children: [
                                    const Icon(Icons.place_outlined,
                                        size: 13, color: SAC.txtMuted),
                                    const SizedBox(width: 4),
                                    Expanded(
                                        child: Text(talep['bolge'],
                                            style: const TextStyle(
                                                fontSize: 12,
                                                color: SAC.txtSecond))),
                                  ]),
                                  const SizedBox(height: 3),
                                  Row(children: [
                                    const Icon(Icons.inventory_2_outlined,
                                        size: 13, color: SAC.txtMuted),
                                    const SizedBox(width: 4),
                                    Text("${talep['miktar']} adet",
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: SAC.txtSecond)),
                                    if (talep['etkilenenKisiSayisi'] != null &&
                                        talep['etkilenenKisiSayisi'] > 0) ...[
                                      const SizedBox(width: 10),
                                      const Icon(Icons.people_outline,
                                          size: 13, color: SAC.txtMuted),
                                      const SizedBox(width: 4),
                                      Text(
                                          "${talep['etkilenenKisiSayisi']} kişi",
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: SAC.txtSecond)),
                                    ],
                                  ]),
                                  if (talep['aciklama'] != null &&
                                      talep['aciklama']
                                          .toString()
                                          .isNotEmpty) ...[
                                    const SizedBox(height: 3),
                                    Text(talep['aciklama'],
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: SAC.txtMuted,
                                            fontStyle: FontStyle.italic)),
                                  ],
                                  const SizedBox(height: 8),
                                  const Divider(
                                      height: 1,
                                      color: Color(0xFFEEF2F7)),
                                  const SizedBox(height: 8),
                                  Row(children: [
                                    Icon(_durumIkonu(durum),
                                        size: 14, color: durumRenk),
                                    const SizedBox(width: 5),
                                    Text(durum,
                                        style: TextStyle(
                                            fontWeight: FontWeight.w700,
                                            color: durumRenk,
                                            fontSize: 12)),
                                    if (talep['bozulabilirGerekli'] ==
                                        true) ...[
                                      const SizedBox(width: 12),
                                      const Icon(Icons.ac_unit_rounded,
                                          size: 12, color: SAC.coldChain),
                                      const SizedBox(width: 4),
                                      const Text("Soğuk muhafaza",
                                          style: TextStyle(
                                              fontSize: 11,
                                              color: SAC.coldChain,
                                              fontWeight: FontWeight.w600)),
                                    ],
                                  ]),
                                ]),
                          ),
                        ),
                      ]),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
