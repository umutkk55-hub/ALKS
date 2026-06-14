import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_theme.dart';
import 'shared_widgets.dart';
import 'depo_oneri_sayfasi.dart';

class IhtiyacTalepleriTab extends StatelessWidget {
  const IhtiyacTalepleriTab({super.key});

  Color _aciliyetRengi(String aciliyet) {
    switch (aciliyet) {
      case 'Kritik':  return AppColors.alertRed;
      case 'Yüksek': return AppColors.warningAmber;
      case 'Orta':   return AppColors.infoBlue;
      default:        return AppColors.safeGreen;
    }
  }

  Color _durumRengi(String durum) {
    switch (durum) {
      case 'Tamamlandı':   return AppColors.safeGreen;
      case 'Karşılanıyor': return AppColors.infoBlue;
      default:              return AppColors.warningAmber;
    }
  }

  IconData _durumIkonu(String durum) {
    switch (durum) {
      case 'Tamamlandı':   return Icons.check_circle_rounded;
      case 'Karşılanıyor': return Icons.local_shipping_outlined;
      default:              return Icons.hourglass_empty_rounded;
    }
  }

  void _depoOneriSayfasiAc(BuildContext context, String talepId,
      Map<String, dynamic> talepData) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => YoneticiDepoOneriSayfasi(
          talepId: talepId,
          talepData: talepData,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('ihtiyac_talepleri')
          .orderBy('bildirimTarihi', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.steelAccent));
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFDDE4ED)),
                  ),
                  child: const Icon(Icons.notifications_none_outlined,
                      size: 40, color: AppColors.textMuted),
                ),
                const SizedBox(height: 16),
                const Text("Bekleyen ihtiyaç talebi yok.",
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
              ],
            ),
          );
        }

        final talepler = snapshot.data!.docs;
        final bekleyen =
            talepler.where((t) => t['durum'] == 'Beklemede').length;

        return Column(
          children: [
            if (bekleyen > 0)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: const BoxDecoration(
                  color: Color(0xFFFFF3E0),
                  border: Border(bottom: BorderSide(color: Color(0xFFFFE0B2))),
                ),
                child: Row(children: [
                  Container(
                    width: 6, height: 6,
                    decoration: const BoxDecoration(
                        color: AppColors.warningAmber, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$bekleyen bekleyen talep var — Acil işlem gerekiyor',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFE65100),
                        fontSize: 12),
                  ),
                ]),
              ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
                itemCount: talepler.length,
                itemBuilder: (context, i) {
                  final talep = talepler[i];
                  final data = talep.data() as Map<String, dynamic>;
                  final durum = data['durum'] as String? ?? 'Beklemede';
                  final aciliyet = data['aciliyetSeviyesi'] as String? ?? 'Orta';
                  final aciliyetRenk = _aciliyetRengi(aciliyet);
                  final durumRenk = _durumRengi(durum);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: durum == 'Beklemede'
                            ? aciliyetRenk.withOpacity(0.25)
                            : const Color(0xFFDDE4ED),
                      ),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.03),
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
                                        child: Text(
                                          data['ihtiyacTuru'] ?? '',
                                          style: AppTextStyles.cardTitle
                                              .copyWith(fontSize: 15),
                                        ),
                                      ),
                                      StatusBadge(
                                          label: aciliyet,
                                          color: aciliyetRenk),
                                    ]),
                                    const SizedBox(height: 8),
                                    Row(children: [
                                      const Icon(Icons.place_outlined,
                                          size: 13, color: AppColors.textMuted),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(data['bolge'] ?? '',
                                            style: AppTextStyles.cardSubtitle),
                                      ),
                                    ]),
                                    const SizedBox(height: 4),
                                    Row(children: [
                                      const Icon(Icons.inventory_2_outlined,
                                          size: 13, color: AppColors.textMuted),
                                      const SizedBox(width: 4),
                                      Text("${data['miktar']} adet",
                                          style: AppTextStyles.cardSubtitle),
                                      if (data['etkilenenKisiSayisi'] != null &&
                                          (data['etkilenenKisiSayisi'] as int) > 0) ...[
                                        const SizedBox(width: 12),
                                        const Icon(Icons.people_outline,
                                            size: 13, color: AppColors.textMuted),
                                        const SizedBox(width: 4),
                                        Text("${data['etkilenenKisiSayisi']} kişi",
                                            style: AppTextStyles.cardSubtitle),
                                      ],
                                      if (data['bozulabilirGerekli'] == true) ...[
                                        const SizedBox(width: 10),
                                        const Icon(Icons.ac_unit_rounded,
                                            size: 13, color: AppColors.coldChain),
                                        const SizedBox(width: 3),
                                        const Text("Soğuk",
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: AppColors.coldChain,
                                                fontWeight: FontWeight.w600)),
                                      ],
                                    ]),
                                    if (data.containsKey('atananDepoAd') &&
                                        data['atananDepoAd'] != null) ...[
                                      const SizedBox(height: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: AppColors.infoBlue.withOpacity(0.08),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Row(children: [
                                          const Icon(Icons.warehouse_outlined,
                                              size: 12, color: AppColors.infoBlue),
                                          const SizedBox(width: 5),
                                          Expanded(
                                            child: Text(
                                              "Atanan: ${data['atananDepoAd']}",
                                              style: const TextStyle(
                                                  fontSize: 11,
                                                  color: AppColors.infoBlue,
                                                  fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        ]),
                                      ),
                                    ],
                                    const SizedBox(height: 10),
                                    const Divider(
                                        height: 1, color: Color(0xFFEEF2F7)),
                                    const SizedBox(height: 10),
                                    Row(children: [
                                      StatusBadge(
                                          label: durum,
                                          color: durumRenk,
                                          icon: _durumIkonu(durum)),
                                      const Spacer(),
                                      if (durum == 'Beklemede')
                                        ElevatedButton.icon(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.navyMid,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                            shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(8)),
                                            elevation: 0,
                                          ),
                                          icon: const Icon(
                                              Icons.auto_awesome_outlined,
                                              size: 14),
                                          label: const Text("Depo Öner",
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700)),
                                          onPressed: () => _depoOneriSayfasiAc(
                                              context, talep.id, data),
                                        ),
                                      if (durum == 'Karşılanıyor')
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 7),
                                          decoration: BoxDecoration(
                                            color: AppColors.infoBlue.withOpacity(0.08),
                                            borderRadius: BorderRadius.circular(8),
                                            border: Border.all(
                                                color: AppColors.infoBlue.withOpacity(0.3)),
                                          ),
                                          child: const Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(Icons.hourglass_top_rounded,
                                                  size: 13,
                                                  color: AppColors.infoBlue),
                                              SizedBox(width: 5),
                                              Text("Depo Sorumlusu Bekliyor",
                                                  style: TextStyle(
                                                      fontSize: 11,
                                                      color: AppColors.infoBlue,
                                                      fontWeight:
                                                          FontWeight.w600)),
                                            ],
                                          ),
                                        ),
                                    ]),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
